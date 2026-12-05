package services

import (
	"testing"
	"time"

	"enznrinn/api/internal/models"
)

func jakarta(t *testing.T) *time.Location {
	t.Helper()
	loc, err := time.LoadLocation("Asia/Jakarta")
	if err != nil {
		t.Fatalf("load location: %v", err)
	}
	return loc
}

func TestPhaseFor(t *testing.T) {
	cases := []struct {
		day  int
		want models.CyclePhase
	}{
		{1, models.PhaseMenstruation},
		{5, models.PhaseMenstruation},
		{6, models.PhaseFollicular},
		{12, models.PhaseFollicular},
		{13, models.PhaseOvulation},
		{14, models.PhaseOvulation},
		{15, models.PhaseLuteal},
		{28, models.PhaseLuteal},
	}
	for _, c := range cases {
		if got := phaseFor(c.day, 5); got != c.want {
			t.Errorf("phaseFor(%d,5) = %q, want %q", c.day, got, c.want)
		}
	}
}

func TestCycleStatusFirstDay(t *testing.T) {
	loc := jakarta(t)
	now := time.Date(2026, 3, 10, 20, 0, 0, 0, loc) // 20:00 WIB, still the 10th
	data := models.CycleData{CycleLength: 28, PeriodDuration: 5}

	st := cycleStatus(now, data, now, loc)
	if !st.HasStarted || st.DayInCycle != 1 || !st.IsPeriodDay {
		t.Fatalf("unexpected status: %+v", st)
	}
	if st.Phase == nil || *st.Phase != models.PhaseMenstruation {
		t.Fatalf("phase = %v, want menstruation", st.Phase)
	}
	if st.DaysUntil != 28 {
		t.Fatalf("daysUntil = %d, want 28", st.DaysUntil)
	}
	if st.NextPeriodDate != "2026-04-07" {
		t.Fatalf("nextPeriodDate = %s, want 2026-04-07", st.NextPeriodDate)
	}
}

func TestCycleStatusRollsForward(t *testing.T) {
	loc := jakarta(t)
	now := time.Date(2026, 3, 10, 9, 0, 0, 0, loc)
	start := now.AddDate(0, 0, -28)
	data := models.CycleData{CycleLength: 28, PeriodDuration: 5}

	st := cycleStatus(start, data, now, loc)
	if st.DayInCycle != 1 || st.DaysUntil != 28 {
		t.Fatalf("dayInCycle=%d daysUntil=%d, want 1/28", st.DayInCycle, st.DaysUntil)
	}
}

func TestCycleStatusBeforeStart(t *testing.T) {
	loc := jakarta(t)
	now := time.Date(2026, 3, 10, 9, 0, 0, 0, loc)
	data := models.CycleData{CycleLength: 28, PeriodDuration: 5}

	st := cycleStatus(now.AddDate(0, 0, 5), data, now, loc)
	if st.HasStarted || st.DayInCycle != 0 || st.IsPeriodDay || st.Phase != nil {
		t.Fatalf("future start must be inert: %+v", st)
	}
}

func TestCycleWeeksGrid(t *testing.T) {
	loc := jakarta(t)
	now := time.Date(2026, 3, 10, 9, 0, 0, 0, loc)
	start := time.Date(2026, 1, 1, 0, 0, 0, 0, loc)
	data := models.CycleData{CycleLength: 28, PeriodDuration: 5}

	weeks := cycleWeeks(2026, 1, start, data, now, loc)
	if len(weeks) == 0 {
		t.Fatal("no weeks")
	}
	days := 0
	for _, week := range weeks {
		if len(week) != 7 {
			t.Fatalf("week has %d cells, want 7", len(week))
		}
		for _, day := range week {
			if day != nil {
				days++
			}
		}
	}
	if days != 31 {
		t.Fatalf("days = %d, want 31", days)
	}
	// 2026-01-01 is a Thursday: four leading nulls, Sunday-first grid.
	if weeks[0][0] != nil || weeks[0][4] == nil || weeks[0][4].Date != "2026-01-01" {
		t.Fatalf("unexpected leading cell layout: %+v", weeks[0])
	}
}

func TestCycleWeeksTimezoneBoundary(t *testing.T) {
	loc := jakarta(t)
	// 23:30 UTC on Jan 31 is already Feb 1 in Jakarta: "today" must follow WIB.
	now := time.Date(2026, 1, 31, 23, 30, 0, 0, time.UTC)
	start := time.Date(2026, 1, 1, 0, 0, 0, 0, loc)
	data := models.CycleData{CycleLength: 28, PeriodDuration: 5}

	weeks := cycleWeeks(2026, 2, start, data, now, loc)
	if !weeks[0][0].IsToday {
		t.Fatalf("Feb 1 must be today in WIB, got %+v", weeks[0][0])
	}
}

func TestParseCycleStart(t *testing.T) {
	loc := jakarta(t)
	for _, raw := range []string{"2026-01-15", "2026-01-15T00:00:00Z", "2026-01-15T07:00:00+07:00"} {
		got, err := parseCycleStart(raw, loc)
		if err != nil {
			t.Fatalf("parse %q: %v", raw, err)
		}
		if got.Format("2006-01-02") != "2026-01-15" {
			t.Fatalf("parse %q = %s", raw, got.Format("2006-01-02"))
		}
	}
}
