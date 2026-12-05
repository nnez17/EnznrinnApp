package models

import "time"

type User struct {
	ID        int       `json:"id"`
	Name      string    `json:"name"`
	CreatedAt time.Time `json:"createdAt"`
	UpdatedAt time.Time `json:"updatedAt"`
}

// Transaction.Balance is derived per row (running total), never stored.
type Transaction struct {
	ID      string    `json:"id"`
	UserID  int       `json:"-"`
	User    string    `json:"user"`
	Type    string    `json:"type"`
	Amount  int64     `json:"amount"`
	Note    string    `json:"note"`
	Date    time.Time `json:"date"`
	Balance int64     `json:"balance"`
}

type TransactionUpdate struct {
	UserID *int
	Type   *string
	Amount *int64
	Note   *string
	Date   *time.Time
}

type Balance struct {
	Balance      int64 `json:"balance"`
	TotalIncome  int64 `json:"totalIncome"`
	TotalExpense int64 `json:"totalExpense"`
	TodayIncome  int64 `json:"todayIncome"`
	TodayExpense int64 `json:"todayExpense"`
}

// TargetProgress is derived server-side (daysLeft/dailyNeeded depend on the
// app timezone, so the client must not recompute them).
type TargetProgress struct {
	Fraction    float64 `json:"fraction"`
	DaysLeft    int     `json:"daysLeft"`
	DailyNeeded int64   `json:"dailyNeeded"`
	IsCompleted bool    `json:"isCompleted"`
	IsOverdue   bool    `json:"isOverdue"`
}

// Target.CurrentAmount, Progress and Detail are derived from the live balance.
type Target struct {
	ID            string         `json:"id"`
	Name          string         `json:"name,omitempty"`
	TargetAmount  int64          `json:"targetAmount"`
	CurrentAmount int64          `json:"currentAmount"`
	Progress      float64        `json:"progress"`
	Detail        TargetProgress `json:"detail"`
	Deadline      time.Time      `json:"deadline"`
	CreatedAt     time.Time      `json:"createdAt"`
	UpdatedAt     time.Time      `json:"updatedAt"`
}

type TargetUpdate struct {
	TargetAmount *int64
	Deadline     *time.Time
}

type WishlistItem struct {
	ID         string    `json:"id"`
	UserID     int       `json:"-"`
	User       string    `json:"user"`
	Name       string    `json:"name"`
	Price      *int64    `json:"price,omitempty"`
	Priority   string    `json:"priority"`
	Notes      string    `json:"notes,omitempty"`
	IsAchieved bool      `json:"isAchieved"`
	CreatedAt  time.Time `json:"createdAt"`
}

type WishlistUpdate struct {
	Name       *string
	Price      *int64
	Priority   *string
	Notes      *string
	IsAchieved *bool
}

type DiaryEntry struct {
	ID        string    `json:"id"`
	UserID    int       `json:"-"`
	User      string    `json:"user"`
	Date      time.Time `json:"date"`
	Content   string    `json:"content"`
	Mood      string    `json:"mood,omitempty"`
	CreatedAt time.Time `json:"createdAt"`
	UpdatedAt time.Time `json:"updatedAt"`
}

type DiaryUpdate struct {
	Content *string
	Mood    *string
}

type CycleData struct {
	LastPeriodStart string `json:"lastPeriodStart"`
	CycleLength     int    `json:"cycleLength"`
	PeriodDuration  int    `json:"periodDuration"`
}

// HistorySummary is the totals strip above the transaction history list.
type HistorySummary struct {
	Income  int64 `json:"income"`
	Expense int64 `json:"expense"`
	Balance int64 `json:"balance"`
}

// HistoryPage is a filtered transaction list plus its totals, computed once
// on the server so the client never re-aggregates.
type HistoryPage struct {
	Items   []Transaction  `json:"items"`
	Summary HistorySummary `json:"summary"`
	Total   int            `json:"total"`
}

// Dashboard is everything the savings home screen needs, in one round trip:
// the balance, the running-balance ledger, the active target and a short list
// of recent transactions. Previously the client fired five requests
// (transactions + balance + targets + wishlist + diary) on every sync.
type Dashboard struct {
	Balance   Balance      `json:"balance"`
	Recent    []Transaction `json:"recent"`
	Target    *Target      `json:"target"`
	Wishlist  []WishlistItem `json:"wishlist"`
	Diary     []DiaryEntry `json:"diary"`
}

// CyclePhase is the wire name shared with the client.
type CyclePhase string

const (
	PhaseMenstruation CyclePhase = "menstruation"
	PhaseFollicular   CyclePhase = "follicular"
	PhaseOvulation    CyclePhase = "ovulation"
	PhaseLuteal       CyclePhase = "luteal"
)

// CycleStatus is derived for "today" (server clock, app timezone).
type CycleStatus struct {
	DaysUntil      int         `json:"daysUntil"`
	NextPeriodDate string      `json:"nextPeriodDate"`
	IsPeriodDay    bool        `json:"isPeriodDay"`
	Phase          *CyclePhase `json:"phase"`
	DayInCycle     int         `json:"dayInCycle"`
	HasStarted     bool        `json:"hasStarted"`
}

// CycleDay is one calendar cell; null entries are padding.
type CycleDay struct {
	Date       string      `json:"date"`
	Phase      *CyclePhase `json:"phase"`
	DayInCycle int         `json:"dayInCycle"`
	IsFuture   bool        `json:"isFuture"`
	IsToday    bool        `json:"isToday"`
}

// PhaseInfo carries the phase copy and palette (single source of truth).
type PhaseInfo struct {
	Label       string `json:"label"`
	Description string `json:"description"`
	Tips        string `json:"tips"`
	Color       string `json:"color"`
	BgColor     string `json:"bgColor"`
	Icon        string `json:"icon"`
}

// CycleOverview is one month of derived cycle data, ready to render.
type CycleOverview struct {
	Year           int    `json:"year"`
	Month          int    `json:"month"`
	CycleLength    int    `json:"cycleLength"`
	PeriodDuration int    `json:"periodDuration"`
	Status CycleStatus          `json:"status"`
	Weeks  [][]*CycleDay        `json:"weeks"`
	Phases map[string]PhaseInfo `json:"phases"`
}
