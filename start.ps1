#!/usr/bin/env pwsh
# Backstage Development Start Script for Windows

Write-Host "Setting environment variables for Backstage..." -ForegroundColor Yellow

# Set environment variables for port configuration
$env:PORT = "3001"
$env:APP_PORT = "3001" 
$env:FRONTEND_PORT = "3001"

Write-Host "Starting Backstage on port 3001..." -ForegroundColor Green
Write-Host "Frontend URL: http://localhost:3001" -ForegroundColor Cyan
Write-Host "Backend URL: http://localhost:7008" -ForegroundColor Cyan
Write-Host "" 

# Check if yarn is available
if (Get-Command yarn -ErrorAction SilentlyContinue) {
    Write-Host "Using yarn to start Backstage..." -ForegroundColor Blue
    yarn start
} else {
    Write-Host "Yarn not found, using npm..." -ForegroundColor Blue
    npm start
}
