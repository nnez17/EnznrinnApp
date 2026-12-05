package repositories

import (
	"testing"
	"time"

	"enznrinn/api/internal/models"
)

func TestDeriveTargetDetail(t *testing.T) {
	loc := time.FixedZone("WIB", 7*3600)
	now := time.Date(2026, 3, 10, 21, 0, 0, 0, loc)

	completed := models.Target{TargetAmount: 1000, CurrentAmount: 1500,
		Deadline: now.AddDate(0, 0, 10)}
	DeriveTargetDetail(&completed, now, loc)
	if completed.Detail.Fraction != 1 || !completed.Detail.IsCompleted {
		t.Fatalf("completed target: %+v", completed.Detail)
	}
	if completed.Detail.DailyNeeded != 0 {
		t.Fatalf("dailyNeeded = %d, want 0", completed.Detail.DailyNeeded)
	}

	half := models.Target{TargetAmount: 1000, CurrentAmount: 500,
		Deadline: now.AddDate(0, 0, 10)}
	DeriveTargetDetail(&half, now, loc)
	if half.Detail.Fraction != 0.5 {
		t.Fatalf("fraction = %v, want 0.5", half.Detail.Fraction)
	}
	if half.Detail.DaysLeft != 10 {
		t.Fatalf("daysLeft = %d, want 10", half.Detail.DaysLeft)
	}
	if half.Detail.DailyNeeded != 50 {
		t.Fatalf("dailyNeeded = %d, want 50", half.Detail.DailyNeeded)
	}
	if half.Detail.IsOverdue || half.Detail.IsCompleted {
		t.Fatalf("flags wrong: %+v", half.Detail)
	}

	// Deadline 21:00 yesterday is 1 day late once both sides are date-only.
	late := models.Target{TargetAmount: 1000, CurrentAmount: 100,
		Deadline: now.AddDate(0, 0, -1)}
	DeriveTargetDetail(&late, now, loc)
	if late.Detail.DaysLeft != -1 || !late.Detail.IsOverdue {
		t.Fatalf("overdue target: %+v", late.Detail)
	}
	if late.Detail.DailyNeeded != 0 {
		t.Fatalf("dailyNeeded = %d, want 0", late.Detail.DailyNeeded)
	}

	// A negative balance must not produce a negative ring fraction.
	negative := models.Target{TargetAmount: 1000, CurrentAmount: -500,
		Deadline: now.AddDate(0, 0, 5)}
	DeriveTargetDetail(&negative, now, loc)
	if negative.Detail.Fraction != 0 {
		t.Fatalf("fraction = %v, want 0", negative.Detail.Fraction)
	}
}
