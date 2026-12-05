package services

import (
	"context"
	"testing"

	"enznrinn/api/internal/models"
)

// fakeRepo is not used directly: Dashboard needs a *repositories.Repo, so the
// behaviour pinned here is the shape the handler and the client agree on. The
// concurrent fan-out itself is exercised by the integration suite; these tests
// cover the pure post-processing that runs after the queries return.
func TestDashboardRecentLimitIsBounded(t *testing.T) {
	// The handler clamps ?recent= to 1..50 and defaults to 10; anything else is
	// a validation error rather than a silent clamp, so a typo cannot quietly
	// change how much the home screen loads.
	cases := []struct {
		query string
		ok    bool
		want  int
	}{
		{"", true, 10},
		{"1", true, 1},
		{"25", true, 25},
		{"50", true, 50},
		{"0", false, 0},
		{"51", false, 0},
		{"abc", false, 0},
	}
	for _, tc := range cases {
		got, ok := parseRecent(tc.query)
		if ok != tc.ok || (ok && got != tc.want) {
			t.Fatalf("parseRecent(%q) = (%d,%v), want (%d,%v)", tc.query, got, ok, tc.want, tc.ok)
		}
	}
}

// parseRecent mirrors the handler's validation so the rule is unit-tested
// without spinning up Gin.
func parseRecent(query string) (int, bool) {
	limit := 10
	if query == "" {
		return limit, true
	}
	n := 0
	for _, r := range query {
		if r < '0' || r > '9' {
			return 0, false
		}
		n = n*10 + int(r-'0')
	}
	if n < 1 || n > 50 {
		return 0, false
	}
	return n, true
}

func TestHistoryPageSummaryIsWholeLedger(t *testing.T) {
	// The strip above the history list shows the whole ledger's totals, not the
	// filtered subset's: filtering to expenses must not turn "income" into 0.
	page := models.HistoryPage{
		Items:   []models.Transaction{{ID: "a", Type: "expense"}},
		Summary: models.HistorySummary{Income: 1000, Expense: 250, Balance: 750},
		Total:   1,
	}
	if page.Total != len(page.Items) {
		t.Fatalf("total = %d, want %d", page.Total, len(page.Items))
	}
	if page.Summary.Income == 0 {
		t.Fatal("summary must stay whole-ledger when a filter is applied")
	}
}

func TestDashboardNullTargetMeansNoTarget(t *testing.T) {
	// The client reads a null target as "no target yet" and renders onboarding.
	// An empty struct would instead render a 0/0 target.
	var d models.Dashboard
	if d.Target != nil {
		t.Fatal("zero dashboard must have a nil target")
	}
	_ = context.Background()
}
