package services

import (
	"context"
	"time"
	_ "time/tzdata" // zone info without host tzdata (Windows dev, slim images)

	"enznrinn/api/internal/apperr"
	"enznrinn/api/internal/models"
)

// Cycle math and the phase catalog live here: the client renders only what
// this endpoint returns (PRD §8 — no business logic in widgets).

// Location is the app's civil timezone; "today" must match the phone, not UTC.
func (s *Service) Location() *time.Location {
	loc, err := time.LoadLocation(s.timezone)
	if err != nil {
		return time.UTC
	}
	return loc
}

func dayOnly(t time.Time, loc *time.Location) time.Time {
	t = t.In(loc)
	return time.Date(t.Year(), t.Month(), t.Day(), 0, 0, 0, 0, loc)
}

func diffDays(a, b time.Time) int {
	return int(dayOnly(a, a.Location()).Sub(dayOnly(b, b.Location())).Hours() / 24)
}

func phaseFor(dayInCycle, periodDuration int) models.CyclePhase {
	switch {
	case dayInCycle <= periodDuration:
		return models.PhaseMenstruation
	case dayInCycle <= 12:
		return models.PhaseFollicular
	case dayInCycle <= 14:
		return models.PhaseOvulation
	default:
		return models.PhaseLuteal
	}
}

// phaseCatalog is static copy + palette; returned once per overview request so
// labels/colors/tips have exactly one source of truth.
func phaseCatalog() map[string]models.PhaseInfo {
	return map[string]models.PhaseInfo{
		"menstruation": {
			Label:       "Menstruasi",
			Description: "Fase menstruasi adalah awal dari siklus, ditandai dengan keluarnya darah dari vagina. Rata-rata berlangsung 3–7 hari.",
			Tips:        "Istirahat cukup, kompres hangat di perut, hindari makanan dingin, dan perbanyak minum air putih.",
			Color:       "#D9535C",
			BgColor:     "#FDE8EA",
			Icon:        "drop",
		},
		"follicular": {
			Label:       "Folikular",
			Description: "Fase folikular dimulai setelah menstruasi. Tubuh mempersiapkan sel telur untuk ovulasi. Energi biasanya meningkat.",
			Tips:        "Waktunya olahraga ringan, makan bergizi, dan produktif. Kulit biasanya lebih cerah di fase ini.",
			Color:       "#4E9A3F",
			BgColor:     "#EAF5E6",
			Icon:        "leaf",
		},
		"ovulation": {
			Label:       "Ovulasi (Masa Subur)",
			Description: "Ovulasi adalah puncak kesuburan. Sel telur dilepaskan dan siap dibuahi. Terjadi sekitar hari ke-13 hingga 14.",
			Tips:        "Jika merencanakan kehamilan, ini waktu terbaik. Jika tidak, gunakan proteksi. Libido biasanya meningkat.",
			Color:       "#B8860B",
			BgColor:     "#FDF6DF",
			Icon:        "sparkles",
		},
		"luteal": {
			Label:       "Luteal (PMS)",
			Description: "Fase luteal terjadi setelah ovulasi hingga haid berikutnya. Hormon progesteron naik, gejala PMS mungkin muncul.",
			Tips:        "Kurangi garam dan gula, kelola stres, siapkan cokelat hitam. Mood swing itu normal di fase ini.",
			Color:       "#8A63B8",
			BgColor:     "#F1EBF9",
			Icon:        "moon",
		},
	}
}

func parseCycleStart(raw string, loc *time.Location) (time.Time, error) {
	if t, err := time.Parse(time.RFC3339, raw); err == nil {
		return dayOnly(t, loc), nil
	}
	t, err := time.ParseInLocation("2006-01-02", raw, loc)
	if err != nil {
		return time.Time{}, err
	}
	return dayOnly(t, loc), nil
}

// cycleStatus derives the current phase/countdown from the stored config.
func cycleStatus(start time.Time, data models.CycleData, now time.Time, loc *time.Location) models.CycleStatus {
	today := dayOnly(now, loc)
	lmp := dayOnly(start, loc)
	diff := diffDays(today, lmp)

	hasStarted := diff >= 0
	dayInCycle := 0
	if hasStarted {
		dayInCycle = diff%data.CycleLength + 1
	}

	status := models.CycleStatus{
		HasStarted:  hasStarted,
		DayInCycle:  dayInCycle,
		IsPeriodDay: hasStarted && dayInCycle <= data.PeriodDuration,
	}
	if hasStarted {
		phase := phaseFor(dayInCycle, data.PeriodDuration)
		status.Phase = &phase
		cyclesSince := diff / data.CycleLength
		next := lmp.AddDate(0, 0, (cyclesSince+1)*data.CycleLength)
		status.NextPeriodDate = next.Format("2006-01-02")
		status.DaysUntil = diffDays(next, today)
	}
	return status
}

// cycleWeeks builds the month grid (weeks × 7, Sunday first, leading/trailing
// nulls) with the phase of each day.
func cycleWeeks(year, month int, start time.Time, data models.CycleData, now time.Time, loc *time.Location) [][]*models.CycleDay {
	today := dayOnly(now, loc)
	lmp := dayOnly(start, loc)
	first := time.Date(year, time.Month(month), 1, 0, 0, 0, 0, loc)
	daysInMonth := time.Date(year, time.Month(month)+1, 0, 0, 0, 0, 0, loc).Day()

	weeks := make([][]*models.CycleDay, 0, 6)
	week := make([]*models.CycleDay, 7)
	col := int(first.Weekday()) // Sunday = 0

	for d := 1; d <= daysInMonth; d++ {
		date := time.Date(year, time.Month(month), d, 0, 0, 0, 0, loc)
		diff := diffDays(date, lmp)
		started := diff >= 0
		dayInCycle := 0
		var phase *models.CyclePhase
		if started {
			dayInCycle = diff%data.CycleLength + 1
			p := phaseFor(dayInCycle, data.PeriodDuration)
			phase = &p
		}
		week[col] = &models.CycleDay{
			Date:       date.Format("2006-01-02"),
			Phase:      phase,
			DayInCycle: dayInCycle,
			IsFuture:   date.After(today),
			IsToday:    date.Equal(today),
		}
		col++
		if col == 7 {
			weeks = append(weeks, week)
			week = make([]*models.CycleDay, 7)
			col = 0
		}
	}
	if col > 0 {
		weeks = append(weeks, week)
	}
	return weeks
}

// CycleOverview is everything the tracker screen draws for one month.
func (s *Service) CycleOverview(ctx context.Context, year, month int) (*models.CycleOverview, error) {
	if month < 1 || month > 12 {
		return nil, apperr.Validation("Bulan tidak valid.")
	}
	if year < 2000 || year > 2100 {
		return nil, apperr.Validation("Tahun tidak valid.")
	}

	stored, err := s.repo.LoadCycle(ctx)
	if err != nil {
		return nil, apperr.Database()
	}
	if stored == nil {
		return nil, nil // not configured yet → client shows onboarding
	}

	loc := s.Location()
	start, err := parseCycleStart(stored.LastPeriodStart, loc)
	if err != nil {
		return nil, apperr.Validation("Tanggal haid terakhir tidak valid.")
	}
	data := models.CycleData{
		CycleLength:    stored.CycleLength,
		PeriodDuration: stored.PeriodDuration,
	}
	now := time.Now()

	return &models.CycleOverview{
		Year:           year,
		Month:          month,
		CycleLength:    data.CycleLength,
		PeriodDuration: data.PeriodDuration,
		Status:         cycleStatus(start, data, now, loc),
		Weeks:  cycleWeeks(year, month, start, data, now, loc),
		Phases: phaseCatalog(),
	}, nil
}
