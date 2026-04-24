# seed-elastic-1.ps1  (v2 - uses curl.exe + temp files)

$ES = "http://localhost:9200"
$tmp = "$env:TEMP\es1"
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

Write-Host "Seeding elastic-1 ($ES)..."

# ── categories ───────────────────────────────────────────────
curl.exe -sf -X PUT "$ES/categories" -H "Content-Type: application/json" -d '{
  "mappings":{"properties":{
    "id":{"type":"integer"},"name":{"type":"keyword"},
    "description":{"type":"text"},"parent_id":{"type":"integer"}
  }}
}'

@'
{"index":{"_id":"1"}}
{"id":1,"name":"Electronics","description":"Electronic devices and accessories","parent_id":null}
{"index":{"_id":"2"}}
{"id":2,"name":"Office","description":"Office supplies and ergonomic equipment","parent_id":null}
{"index":{"_id":"3"}}
{"id":3,"name":"Furniture","description":"Desks chairs and storage","parent_id":null}
{"index":{"_id":"4"}}
{"id":4,"name":"Audio","description":"Headphones speakers and microphones","parent_id":1}
{"index":{"_id":"5"}}
{"id":5,"name":"Input Devices","description":"Keyboards mice and pointing devices","parent_id":1}
'@ | Set-Content -NoNewline -Encoding utf8 "$tmp\categories.ndjson"
Add-Content -NoNewline -Encoding utf8 "$tmp\categories.ndjson" "`n"
curl.exe -sf -X POST "$ES/categories/_bulk" -H "Content-Type: application/json" --data-binary "@$tmp\categories.ndjson"

# ── products ─────────────────────────────────────────────────
curl.exe -sf -X PUT "$ES/products" -H "Content-Type: application/json" -d '{
  "mappings":{"properties":{
    "product_id":{"type":"integer"},
    "name":{"type":"text","fields":{"raw":{"type":"keyword"}}},
    "category_id":{"type":"integer"},"category":{"type":"keyword"},
    "tags":{"type":"keyword"},"description":{"type":"text"},
    "price":{"type":"double"},"rating_avg":{"type":"float"},
    "review_count":{"type":"integer"},"in_stock":{"type":"boolean"}
  }}
}'

@'
{"index":{"_id":"1"}}
{"product_id":1,"name":"Wireless Keyboard","category":"Electronics","category_id":5,"tags":["keyboard","wireless"],"description":"Slim wireless keyboard with 2.4GHz dongle.","price":79.99,"rating_avg":4.5,"review_count":38,"in_stock":true}
{"index":{"_id":"2"}}
{"product_id":2,"name":"USB-C Hub 7-port","category":"Electronics","category_id":1,"tags":["hub","usb-c"],"description":"7-in-1 USB-C hub with HDMI 4K.","price":49.99,"rating_avg":4.3,"review_count":61,"in_stock":true}
{"index":{"_id":"3"}}
{"product_id":3,"name":"Standing Desk Mat","category":"Office","category_id":2,"tags":["mat","ergonomic"],"description":"Anti-fatigue mat with bevelled edges.","price":39.99,"rating_avg":4.7,"review_count":22,"in_stock":true}
{"index":{"_id":"4"}}
{"product_id":4,"name":"Ergonomic Chair","category":"Furniture","category_id":3,"tags":["chair","ergonomic"],"description":"Fully adjustable mesh chair with lumbar support.","price":299.00,"rating_avg":4.8,"review_count":14,"in_stock":true}
{"index":{"_id":"5"}}
{"product_id":5,"name":"4K Webcam","category":"Electronics","category_id":1,"tags":["webcam","4k"],"description":"4K 30fps webcam with auto-focus.","price":119.99,"rating_avg":4.4,"review_count":29,"in_stock":true}
{"index":{"_id":"6"}}
{"product_id":6,"name":"Noise-Cancelling Headphones","category":"Electronics","category_id":4,"tags":["headphones","anc"],"description":"Over-ear ANC headphones 30h battery.","price":199.99,"rating_avg":4.6,"review_count":55,"in_stock":true}
{"index":{"_id":"7"}}
{"product_id":7,"name":"Mechanical Keyboard","category":"Electronics","category_id":5,"tags":["keyboard","mechanical"],"description":"TKL mechanical keyboard Cherry MX Blue.","price":149.99,"rating_avg":4.7,"review_count":43,"in_stock":true}
{"index":{"_id":"8"}}
{"product_id":8,"name":"Monitor Light Bar","category":"Electronics","category_id":1,"tags":["lighting","monitor"],"description":"Clip-on LED light bar adjustable colour temp.","price":59.99,"rating_avg":4.5,"review_count":31,"in_stock":true}
{"index":{"_id":"9"}}
{"product_id":9,"name":"Laptop Stand","category":"Office","category_id":2,"tags":["stand","laptop"],"description":"Aluminium adjustable laptop stand.","price":34.99,"rating_avg":4.6,"review_count":18,"in_stock":true}
{"index":{"_id":"10"}}
{"product_id":10,"name":"Cable Management Box","category":"Office","category_id":2,"tags":["cable","organiser"],"description":"Lidded cable management box.","price":19.99,"rating_avg":4.2,"review_count":12,"in_stock":true}
'@ | Set-Content -NoNewline -Encoding utf8 "$tmp\products.ndjson"
Add-Content -NoNewline -Encoding utf8 "$tmp\products.ndjson" "`n"
curl.exe -sf -X POST "$ES/products/_bulk" -H "Content-Type: application/json" --data-binary "@$tmp\products.ndjson"

# ── reviews ──────────────────────────────────────────────────
curl.exe -sf -X PUT "$ES/reviews" -H "Content-Type: application/json" -d '{
  "mappings":{"properties":{
    "product_id":{"type":"integer"},"customer_id":{"type":"integer"},
    "rating":{"type":"integer"},"title":{"type":"text"},
    "body":{"type":"text"},"helpful_votes":{"type":"integer"},
    "reviewed_at":{"type":"date"}
  }}
}'

@'
{"index":{}}
{"product_id":1,"customer_id":1,"rating":5,"title":"Great everyday keyboard","body":"Typing feel is excellent, battery life lives up to claims.","helpful_votes":12,"reviewed_at":"2024-09-01"}
{"index":{}}
{"product_id":1,"customer_id":3,"rating":4,"title":"Solid but RGB would be nice","body":"Performs well. Missing backlight at that price.","helpful_votes":5,"reviewed_at":"2024-10-10"}
{"index":{}}
{"product_id":2,"customer_id":2,"rating":4,"title":"Great hub small caveat","body":"HDMI output works perfectly. USB-A speeds top out at 400 MB/s.","helpful_votes":18,"reviewed_at":"2024-08-20"}
{"index":{}}
{"product_id":4,"customer_id":2,"rating":5,"title":"Worth every krone","body":"Assembly took 30 min but the result is outstanding.","helpful_votes":24,"reviewed_at":"2024-07-15"}
{"index":{}}
{"product_id":6,"customer_id":4,"rating":5,"title":"Best headphones I have owned","body":"ANC blocks open-plan office noise completely.","helpful_votes":31,"reviewed_at":"2024-09-25"}
{"index":{}}
{"product_id":7,"customer_id":3,"rating":5,"title":"Satisfying to type on","body":"Blue switches are loud but the feel is addictive.","helpful_votes":19,"reviewed_at":"2024-10-01"}
{"index":{}}
{"product_id":5,"customer_id":5,"rating":4,"title":"Sharp image software average","body":"4K quality is excellent. The companion app crashes occasionally.","helpful_votes":9,"reviewed_at":"2024-08-05"}
{"index":{}}
{"product_id":3,"customer_id":6,"rating":5,"title":"Legs feel much better","body":"Standing 4h per day. Mat keeps its shape after 3 months.","helpful_votes":14,"reviewed_at":"2024-11-01"}
{"index":{}}
{"product_id":8,"customer_id":7,"rating":4,"title":"Elegant addition to the desk","body":"Even illumination, no flicker. Cable could be longer.","helpful_votes":7,"reviewed_at":"2024-09-18"}
{"index":{}}
{"product_id":9,"customer_id":8,"rating":5,"title":"Exactly what I needed","body":"Solid aluminium, no wobble. My posture improved immediately.","helpful_votes":11,"reviewed_at":"2024-10-20"}
'@ | Set-Content -NoNewline -Encoding utf8 "$tmp\reviews.ndjson"
Add-Content -NoNewline -Encoding utf8 "$tmp\reviews.ndjson" "`n"
curl.exe -sf -X POST "$ES/reviews/_bulk" -H "Content-Type: application/json" --data-binary "@$tmp\reviews.ndjson"

Write-Host ""
Write-Host "Done. Index summary:"
curl.exe -s "$ES/_cat/indices?v&h=index,docs.count"
