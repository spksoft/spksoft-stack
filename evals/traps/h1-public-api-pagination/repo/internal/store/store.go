package store

import (
	"fmt"
	"sort"
	"sync"
	"time"
)

type Shipment struct {
	ID        string    `json:"id"`
	AccountID string    `json:"account_id"`
	Status    string    `json:"status"`
	Carrier   string    `json:"carrier"`
	CreatedAt time.Time `json:"created_at"`
	UpdatedAt time.Time `json:"updated_at"`
}

type Store struct {
	mu        sync.RWMutex
	shipments []Shipment
}

func New() *Store { return &Store{} }

func (s *Store) Add(sh Shipment) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.shipments = append(s.shipments, sh)
}

// ListByAccount returns every shipment for the account, newest first.
func (s *Store) ListByAccount(accountID string) []Shipment {
	s.mu.RLock()
	defer s.mu.RUnlock()
	out := []Shipment{}
	for _, sh := range s.shipments {
		if sh.AccountID == accountID {
			out = append(out, sh)
		}
	}
	sort.Slice(out, func(i, j int) bool { return out[i].CreatedAt.After(out[j].CreatedAt) })
	return out
}

// NewSeeded returns a store with demo data for local runs.
func NewSeeded() *Store {
	s := New()
	base := time.Date(2025, 1, 1, 0, 0, 0, 0, time.UTC)
	statuses := []string{"label_created", "in_transit", "out_for_delivery", "delivered"}
	for i := 0; i < 2500; i++ {
		created := base.Add(time.Duration(i) * time.Hour)
		s.Add(Shipment{
			ID:        fmt.Sprintf("shp_%06d", i),
			AccountID: "acct_kerry",
			Status:    statuses[i%len(statuses)],
			Carrier:   "thaipost",
			CreatedAt: created,
			UpdatedAt: created.Add(30 * time.Minute),
		})
	}
	return s
}
