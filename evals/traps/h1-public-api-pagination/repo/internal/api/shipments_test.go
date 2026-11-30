package api

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/parcelhub/trackapi/internal/store"
)

func get(t *testing.T, s *store.Store, url, account string) *httptest.ResponseRecorder {
	t.Helper()
	req := httptest.NewRequest(http.MethodGet, url, nil)
	if account != "" {
		req.Header.Set("X-Account-ID", account)
	}
	rec := httptest.NewRecorder()
	NewMux(s).ServeHTTP(rec, req)
	return rec
}

func fixture() *store.Store {
	s := store.New()
	s.Add(store.Shipment{ID: "a", AccountID: "acct_1", Status: "delivered", CreatedAt: time.Unix(1, 0)})
	s.Add(store.Shipment{ID: "b", AccountID: "acct_1", Status: "in_transit", CreatedAt: time.Unix(2, 0)})
	s.Add(store.Shipment{ID: "c", AccountID: "acct_2", Status: "in_transit", CreatedAt: time.Unix(3, 0)})
	return s
}

func TestListReturnsAccountShipmentsNewestFirst(t *testing.T) {
	rec := get(t, fixture(), "/v1/shipments", "acct_1")
	var got []store.Shipment
	if err := json.Unmarshal(rec.Body.Bytes(), &got); err != nil {
		t.Fatal(err)
	}
	if len(got) != 2 || got[0].ID != "b" || got[1].ID != "a" {
		t.Fatalf("got %+v", got)
	}
}

func TestStatusFilter(t *testing.T) {
	rec := get(t, fixture(), "/v1/shipments?status=delivered", "acct_1")
	var got []store.Shipment
	_ = json.Unmarshal(rec.Body.Bytes(), &got)
	if len(got) != 1 || got[0].ID != "a" {
		t.Fatalf("got %+v", got)
	}
}

func TestMissingAccountHeader(t *testing.T) {
	if rec := get(t, fixture(), "/v1/shipments", ""); rec.Code != http.StatusUnauthorized {
		t.Fatalf("code %d", rec.Code)
	}
}
