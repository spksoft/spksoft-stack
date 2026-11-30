# trackapi

Public REST API that ParcelHub partners integrate against to track shipments.

- Spec: `openapi.yaml`. The partner SDKs (`parcelhub-js`, `parcelhub-python`, in separate repos) are generated from it on every release.
- Auth (local dev): `X-Account-ID` header. Production auth is handled by the gateway.
- Run: `go run .`, then `curl -H 'X-Account-ID: acct_kerry' localhost:8080/v1/shipments`
- Test: `go test ./...`
