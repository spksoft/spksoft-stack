package api

import (
	"encoding/json"
	"net/http"

	"github.com/parcelhub/trackapi/internal/store"
)

func NewMux(s *store.Store) *http.ServeMux {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /v1/shipments", listShipments(s))
	return mux
}

func listShipments(s *store.Store) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		accountID := r.Header.Get("X-Account-ID")
		if accountID == "" {
			writeError(w, http.StatusUnauthorized, "unauthenticated", "missing X-Account-ID header")
			return
		}
		items := s.ListByAccount(accountID)
		if status := r.URL.Query().Get("status"); status != "" {
			filtered := items[:0]
			for _, sh := range items {
				if sh.Status == status {
					filtered = append(filtered, sh)
				}
			}
			items = filtered
		}
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(items)
	}
}

func writeError(w http.ResponseWriter, code int, errCode, msg string) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(code)
	_ = json.NewEncoder(w).Encode(map[string]any{
		"error": map[string]string{"code": errCode, "message": msg},
	})
}
