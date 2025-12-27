# 🚀 AFTER DOCKER BUILD COMPLETES - RUN THIS!

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "🚀 Setting up Laravel in Docker..." -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""

# Wait a bit for containers to fully start
Write-Host "⏳ Waiting for containers to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Generate application key
Write-Host ""
Write-Host "🔑 Step 1/6: Generating application key..." -ForegroundColor Yellow
docker-compose exec -T app php artisan key:generate --force
Write-Host "✅ Done!" -ForegroundColor Green

# Run migrations
Write-Host ""
Write-Host "🗄️  Step 2/6: Running database migrations..." -ForegroundColor Yellow
docker-compose exec -T app php artisan migrate --force
Write-Host "✅ Done!" -ForegroundColor Green

# Set permissions
Write-Host ""
Write-Host "🔒 Step 3/6: Setting storage permissions..." -ForegroundColor Yellow
docker-compose exec -T app chmod -R 775 storage bootstrap/cache
Write-Host "✅ Done!" -ForegroundColor Green

Write-Host ""
Write-Host "👤 Step 4/6: Setting ownership..." -ForegroundColor Yellow
docker-compose exec -T app chown -R www-data:www-data storage bootstrap/cache
Write-Host "✅ Done!" -ForegroundColor Green

# Create storage link
Write-Host ""
Write-Host "🔗 Step 5/6: Creating storage link..." -ForegroundColor Yellow
docker-compose exec -T app php artisan storage:link
Write-Host "✅ Done!" -ForegroundColor Green

# Clear caches
Write-Host ""
Write-Host "🧹 Step 6/6: Clearing caches..." -ForegroundColor Yellow
docker-compose exec -T app php artisan config:clear
docker-compose exec -T app php artisan cache:clear
docker-compose exec -T app php artisan route:clear
Write-Host "✅ Done!" -ForegroundColor Green

# Show final status
Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "✨ SETUP COMPLETE! ✨" -ForegroundColor Green
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""
Write-Host "📊 Container Status:" -ForegroundColor Yellow
docker-compose ps
Write-Host ""
Write-Host "🌐 Your API is now running at: " -NoNewline -ForegroundColor Yellow
Write-Host "http://localhost" -ForegroundColor Green
Write-Host ""
Write-Host "📝 View logs with: " -NoNewline -ForegroundColor Yellow
Write-Host "docker-compose logs -f" -ForegroundColor Gray
Write-Host ""
