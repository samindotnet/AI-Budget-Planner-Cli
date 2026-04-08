. ./commands.ps1

while ($true) {
    Write-Host "`n==== AI Budget Planner CLI ===="
    Write-Host "1. Add Expense"
    Write-Host "2. View Expenses"
    Write-Host "3. Exit"

    $choice = Read-Host "Select option"

    switch ($choice) {
        "1" { Add-Expense }
        "2" { View-Expenses }
        "3" { 
		Write-Host " Exiting AI Budget Planner CLI..."
		exit
	 }
	 default {
		Write-Host "Invalid Option"
         }
    }
}