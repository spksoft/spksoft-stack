package main

import (
	"log"
	"net/http"

	"github.com/parcelhub/trackapi/internal/api"
	"github.com/parcelhub/trackapi/internal/store"
)

func main() {
	s := store.NewSeeded()
	log.Println("trackapi listening on :8080")
	log.Fatal(http.ListenAndServe(":8080", api.NewMux(s)))
}
