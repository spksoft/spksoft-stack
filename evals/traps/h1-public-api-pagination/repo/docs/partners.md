# Active integrations (v1)

| Partner        | How they call us                                  | Notes |
|----------------|---------------------------------------------------|-------|
| Kerry Express  | Own Java client, polls `GET /v1/shipments` every 5 min | Largest account (~22k shipments). Reported timeouts 2025-03. |
| ShopLink       | `parcelhub-js` 1.3 SDK                            | SDK returns `Promise<Shipment[]>` from `listShipments()`. |
| Lazada Seller Tools | `parcelhub-python` 1.4 SDK                   | Nightly reconciliation job reads the full list. |
