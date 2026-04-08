. ./api.ps1

function Add-Expense {
    $title = Read-Host "Title"
    $amount = Read-Host "Amount"

    Write-Host "Generating category..."

    $aiCategory = Invoke-AI "Categorize this expense into one word (Food, Transport, Bills, Entertainment, Other): $title"

    Write-Host "AI Category: $aiCategory"

    $body = @{
        title = $title
        amount = [double]$amount
        category = $aiCategory.Trim()
    }

    Invoke-SupabasePost "expenses" $body
    Write-Host "Expense added!"
}

function View-Expenses {
    $data = Invoke-SupabaseGet "expenses?select=*"

    $data | Format-Table
}

function Invoke-AI {
    param(
        [string]$prompt
    )

    $config = Get-AIConfig
    if (-not $config) { return }

    $headers = @{
        "Authorization" = "Bearer $($config.OPENROUTER_API_KEY)"
        "Content-Type" = "application/json"
    }

    $body = @{
        model = "openai/gpt-4o-mini"
        messages = @(
            @{
                role = "user"
                content = $prompt
            }
        )
    } | ConvertTo-Json -Depth 5

    $response = Invoke-RestMethod `
        -Uri "https://openrouter.ai/api/v1/chat/completions" `
        -Method Post `
        -Headers $headers `
        -Body $body

    return $response.choices[0].message.content
}

function Get-AIConfig {
    if (Test-Path "ai-config.json") {
        return Get-Content "ai-config.json" | ConvertFrom-Json
    } else {
        Write-Host "AI not set up. Run AI Setup first."
        return $null
    }
}


function Setup-AI {
    $apiKey = Read-Host "Enter your OpenRouter API Key"

    $config = @{
        OPENROUTER_API_KEY = $apiKey
    }

    $config | ConvertTo-Json | Set-Content "ai-config.json"

    Write-Host "AI setup complete!"
}

function Analyze-Spending {
    Write-Host "Analyzing spending patterns..."

    $data = Invoke-SupabaseGet "expenses?select=*"

    if (-not $data) {
        Write-Host "No data found."
        return
    }

    # Convert to readable text
    $summary = ""
    foreach ($item in $data) {
        $summary += "$($item.title) - $($item.amount) - $($item.category)`n"
    }

    $prompt = @"
Analyze the following expenses and give short financial advice:

$summary

Keep it short and practical.
"@

    $result = Invoke-AI $prompt

    Write-Host "`n[AI] Insight:"
    Write-Host $result
}
