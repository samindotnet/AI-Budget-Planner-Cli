. ./config.ps1

function Invoke-SupabaseGet($endpoint) {
    Invoke-RestMethod `
        -Uri "$SUPABASE_URL/rest/v1/$endpoint" `
        -Headers $headers `
        -Method Get
}

function Invoke-SupabasePost($endpoint, $body) {
    Invoke-RestMethod `
        -Uri "$SUPABASE_URL/rest/v1/$endpoint" `
        -Headers $headers `
        -Method Post `
        -Body ($body | ConvertTo-Json)
}