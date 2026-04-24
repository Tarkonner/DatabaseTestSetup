# seed-elastic-2.ps1  (v2 - uses curl.exe + temp files)

$ES = "http://localhost:9201"
$tmp = "$env:TEMP\es2"
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

Write-Host "Seeding elastic-2 ($ES)..."

# ── logs ─────────────────────────────────────────────────────
curl.exe -sf -X PUT "$ES/logs" -H "Content-Type: application/json" -d '{
  "mappings":{"properties":{
    "timestamp":{"type":"date"},"level":{"type":"keyword"},
    "service":{"type":"keyword"},"employee_id":{"type":"integer"},
    "message":{"type":"text"},"duration_ms":{"type":"integer"},
    "trace_id":{"type":"keyword"}
  }}
}'

@'
{"index":{}}
{"timestamp":"2024-11-04T08:01:00Z","level":"INFO","service":"auth-service","employee_id":1,"message":"User login successful","duration_ms":45,"trace_id":"a1b2c3d4"}
{"index":{}}
{"timestamp":"2024-11-04T09:15:00Z","level":"INFO","service":"api-gateway","employee_id":2,"message":"GET /products returned 200","duration_ms":120,"trace_id":"b2c3d4e5"}
{"index":{}}
{"timestamp":"2024-11-04T09:30:00Z","level":"WARN","service":"api-gateway","employee_id":2,"message":"Rate limit threshold at 80%","duration_ms":5,"trace_id":"c3d4e5f6"}
{"index":{}}
{"timestamp":"2024-11-04T10:00:00Z","level":"ERROR","service":"order-service","employee_id":3,"message":"Payment gateway timeout after 30s","duration_ms":30000,"trace_id":"d4e5f6a1"}
{"index":{}}
{"timestamp":"2024-11-04T10:45:00Z","level":"INFO","service":"order-service","employee_id":3,"message":"Order 1042 status updated to shipped","duration_ms":88,"trace_id":"e5f6a1b2"}
{"index":{}}
{"timestamp":"2024-11-04T11:20:00Z","level":"DEBUG","service":"search-service","employee_id":4,"message":"Full-text query executed 34 hits","duration_ms":62,"trace_id":"f6a1b2c3"}
{"index":{}}
{"timestamp":"2024-11-04T12:05:00Z","level":"INFO","service":"auth-service","employee_id":5,"message":"Password reset email sent","duration_ms":310,"trace_id":"a1b2c3e7"}
{"index":{}}
{"timestamp":"2024-11-04T13:00:00Z","level":"INFO","service":"report-service","employee_id":6,"message":"Monthly finance report generated","duration_ms":1850,"trace_id":"b2c3d4f8"}
{"index":{}}
{"timestamp":"2024-11-04T14:30:00Z","level":"WARN","service":"deploy-service","employee_id":7,"message":"Kubernetes pod restart detected","duration_ms":200,"trace_id":"c3d4e5a9"}
{"index":{}}
{"timestamp":"2024-11-04T15:10:00Z","level":"ERROR","service":"data-pipeline","employee_id":8,"message":"ETL job failed: null value in non-nullable column","duration_ms":4400,"trace_id":"d4e5f6b0"}
{"index":{}}
{"timestamp":"2024-11-04T15:50:00Z","level":"INFO","service":"design-service","employee_id":9,"message":"Asset bundle uploaded to CDN","duration_ms":720,"trace_id":"e5f6a1c1"}
{"index":{}}
{"timestamp":"2024-11-04T16:40:00Z","level":"INFO","service":"crm-service","employee_id":10,"message":"Lead converted to opportunity","duration_ms":135,"trace_id":"f6a1b2d2"}
'@ | Set-Content -NoNewline -Encoding utf8 "$tmp\logs.ndjson"
Add-Content -NoNewline -Encoding utf8 "$tmp\logs.ndjson" "`n"
curl.exe -sf -X POST "$ES/logs/_bulk" -H "Content-Type: application/json" --data-binary "@$tmp\logs.ndjson"

# ── events ───────────────────────────────────────────────────
curl.exe -sf -X PUT "$ES/events" -H "Content-Type: application/json" -d '{
  "mappings":{"properties":{
    "timestamp":{"type":"date"},"event_type":{"type":"keyword"},
    "customer_id":{"type":"integer"},"session_id":{"type":"keyword"},
    "product_id":{"type":"integer"},"page":{"type":"keyword"}
  }}
}'

@'
{"index":{}}
{"timestamp":"2024-11-04T07:45:00Z","event_type":"page_view","customer_id":1,"session_id":"sess-001","page":"/home"}
{"index":{}}
{"timestamp":"2024-11-04T07:46:10Z","event_type":"product_view","customer_id":1,"session_id":"sess-001","product_id":1,"page":"/products/1"}
{"index":{}}
{"timestamp":"2024-11-04T07:47:30Z","event_type":"add_to_cart","customer_id":1,"session_id":"sess-001","product_id":1,"page":"/products/1"}
{"index":{}}
{"timestamp":"2024-11-04T07:50:00Z","event_type":"purchase","customer_id":1,"session_id":"sess-001","product_id":1,"page":"/checkout"}
{"index":{}}
{"timestamp":"2024-11-04T09:12:00Z","event_type":"page_view","customer_id":2,"session_id":"sess-002","page":"/home"}
{"index":{}}
{"timestamp":"2024-11-04T09:13:45Z","event_type":"product_view","customer_id":2,"session_id":"sess-002","product_id":4,"page":"/products/4"}
{"index":{}}
{"timestamp":"2024-11-04T09:16:00Z","event_type":"purchase","customer_id":2,"session_id":"sess-002","product_id":4,"page":"/checkout"}
{"index":{}}
{"timestamp":"2024-11-04T11:05:00Z","event_type":"search","customer_id":3,"session_id":"sess-003","page":"/search"}
{"index":{}}
{"timestamp":"2024-11-04T11:07:20Z","event_type":"product_view","customer_id":3,"session_id":"sess-003","product_id":7,"page":"/products/7"}
{"index":{}}
{"timestamp":"2024-11-04T11:09:00Z","event_type":"add_to_cart","customer_id":3,"session_id":"sess-003","product_id":7,"page":"/products/7"}
{"index":{}}
{"timestamp":"2024-11-04T11:11:30Z","event_type":"purchase","customer_id":3,"session_id":"sess-003","product_id":7,"page":"/checkout"}
{"index":{}}
{"timestamp":"2024-11-04T14:00:00Z","event_type":"product_view","customer_id":4,"session_id":"sess-004","product_id":6,"page":"/products/6"}
{"index":{}}
{"timestamp":"2024-11-04T14:02:45Z","event_type":"purchase","customer_id":4,"session_id":"sess-004","product_id":6,"page":"/checkout"}
'@ | Set-Content -NoNewline -Encoding utf8 "$tmp\events.ndjson"
Add-Content -NoNewline -Encoding utf8 "$tmp\events.ndjson" "`n"
curl.exe -sf -X POST "$ES/events/_bulk" -H "Content-Type: application/json" --data-binary "@$tmp\events.ndjson"

# ── metrics ──────────────────────────────────────────────────
curl.exe -sf -X PUT "$ES/metrics" -H "Content-Type: application/json" -d '{
  "mappings":{"properties":{
    "timestamp":{"type":"date"},"service":{"type":"keyword"},
    "metric":{"type":"keyword"},"value":{"type":"double"},
    "unit":{"type":"keyword"}
  }}
}'

@'
{"index":{}}
{"timestamp":"2024-11-04T08:00:00Z","service":"api-gateway","metric":"requests_per_min","value":420,"unit":"rpm"}
{"index":{}}
{"timestamp":"2024-11-04T08:00:00Z","service":"api-gateway","metric":"error_rate","value":0.8,"unit":"percent"}
{"index":{}}
{"timestamp":"2024-11-04T09:00:00Z","service":"api-gateway","metric":"requests_per_min","value":680,"unit":"rpm"}
{"index":{}}
{"timestamp":"2024-11-04T10:00:00Z","service":"order-service","metric":"avg_latency_ms","value":185,"unit":"ms"}
{"index":{}}
{"timestamp":"2024-11-04T10:00:00Z","service":"order-service","metric":"orders_per_hour","value":34,"unit":"count"}
{"index":{}}
{"timestamp":"2024-11-04T11:00:00Z","service":"search-service","metric":"queries_per_min","value":95,"unit":"qpm"}
{"index":{}}
{"timestamp":"2024-11-04T12:00:00Z","service":"auth-service","metric":"logins_per_hour","value":210,"unit":"count"}
{"index":{}}
{"timestamp":"2024-11-04T13:00:00Z","service":"report-service","metric":"reports_generated","value":5,"unit":"count"}
'@ | Set-Content -NoNewline -Encoding utf8 "$tmp\metrics.ndjson"
Add-Content -NoNewline -Encoding utf8 "$tmp\metrics.ndjson" "`n"
curl.exe -sf -X POST "$ES/metrics/_bulk" -H "Content-Type: application/json" --data-binary "@$tmp\metrics.ndjson"

Write-Host ""
Write-Host "Done. Index summary:"
curl.exe -s "$ES/_cat/indices?v&h=index,docs.count"
