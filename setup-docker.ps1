# Docker Setup Script for Laravel
# This script will set up everything needed for Docker

Write-Host "🐳 Starting Docker Setup..." -ForegroundColor Cyan
Write-Host ""

# Step 1: Update .env file for Docker
Write-Host "📝 Step 1: Updating .env file for Docker..." -ForegroundColor Yellow

$envPath = ".env"
if (Test-Path $envPath) {
    $envContent = Get-Content $envPath -Raw
    
    # Update DB_HOST
    $envContent = $envContent -replace 'DB_HOST=127\.0\.0\.1', 'DB_HOST=mysql'
    $envContent = $envContent -replace 'DB_HOST=localhost', 'DB_HOST=mysql'
    
    # Update REDIS_HOST
    $envContent = $envContent -replace 'REDIS_HOST=127\.0\.0\.1', 'REDIS_HOST=redis'
    $envContent = $envContent -replace 'REDIS_HOST=localhost', 'REDIS_HOST=redis'
    
    # Ensure QUEUE_CONNECTION is set
    if ($envContent -notmatch 'QUEUE_CONNECTION=') {
        $envContent += "`nQUEUE_CONNECTION=database`n"
    }
    
    Set-Content $envPath $envContent
    Write-Host "✅ .env file updated for Docker" -ForegroundColor Green
} else {
    Write-Host "⚠️  .env file not found, copying from .env.example..." -ForegroundColor Yellow
    Copy-Item .env.example .env
    Write-Host "✅ .env file created" -ForegroundColor Green
}

Write-Host ""

# Step 2: Remove version warning from docker-compose.yml
Write-Host "📝 Step 2: Fixing docker-compose.yml..." -ForegroundColor Yellow
$dockerComposePath = "docker-compose.yml"
if (Test-Path $dockerComposePath) {
    $composeContent = Get-Content $dockerComposePath
    $composeContent = $composeContent | Where-Object { $_ -notmatch "^version:" }
    Set-Content $dockerComposePath $composeContent
    Write-Host "✅ docker-compose.yml updated (removed version warning)" -ForegroundColor Green
}

Write-Host ""

# Step 3: Build and start containers
Write-Host "🏗️  Step 3: Building and starting Docker containers..." -ForegroundColor Yellow
Write-Host "⏱️  This may take 5-10 minutes on first run..." -ForegroundColor Gray
docker-compose up -d --build

Write-Host ""

# Wait for containers to be healthy
Write-Host "⏳ Waiting for containers to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

# Step 4: Generate application key
Write-Host ""
Write-Host "🔑 Step 4: Generating application key..." -ForegroundColor Yellow
docker-compose exec -T app php artisan key:generate
Write-Host "✅ Application key generated" -ForegroundColor Green

# Step 5: Run migrations
Write-Host ""
Write-Host "🗄️  Step 5: Running database migrations..." -ForegroundColor Yellow
docker-compose exec -T app php artisan migrate --force
Write-Host "✅ Migrations completed" -ForegroundColor Green

# Step 6: Set permissions
Write-Host ""
Write-Host "🔒 Step 6: Setting permissions..." -ForegroundColor Yellow
docker-compose exec -T app chmod -R 775 storage bootstrap/cache
docker-compose exec -T app chown -R www-data:www-data storage bootstrap/cache
Write-Host "✅ Permissions set" -ForegroundColor Green

# Step 7: Create storage link
Write-Host ""
Write-Host "🔗 Step 7: Creating storage link..." -ForegroundColor Yellow
docker-compose exec -T app php artisan storage:link
Write-Host "✅ Storage link created" -ForegroundColor Green

# Step 8: Clear caches
Write-Host ""
Write-Host "🧹 Step 8: Clearing caches..." -ForegroundColor Yellow
docker-compose exec -T app php artisan config:clear
docker-compose exec -T app php artisan cache:clear
docker-compose exec -T app php artisan route:clear
Write-Host "✅ Caches cleared" -ForegroundColor Green

# Final status check
Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "✨ Docker Setup Complete! ✨" -ForegroundColor Green
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""
Write-Host "📊 Container Status:" -ForegroundColor Yellow
docker-compose ps
Write-Host ""
Write-Host "🌐 Your API is now running at: http://localhost" -ForegroundColor Green
Write-Host ""
Write-Host "📝 Useful commands:" -ForegroundColor Yellow
Write-Host "  - View logs:           docker-compose logs -f" -ForegroundColor Gray
Write-Host "  - Stop containers:     docker-compose stop" -ForegroundColor Gray
Write-Host "  - Start containers:    docker-compose start" -ForegroundColor Gray
Write-Host "  - Restart containers:  docker-compose restart" -ForegroundColor Gray
Write-Host "  - Run artisan:         docker-compose exec app php artisan [command]" -ForegroundColor Gray
Write-Host ""
