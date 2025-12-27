# Quick Docker Start Script
# Run this after docker-compose up finishes

Write-Host "🚀 Setting up Laravel in Docker..." -ForegroundColor Cyan
Write-Host ""

# Generate application key
Write-Host "🔑 Generating application key..." -ForegroundColor Yellow
docker-compose exec -T app php artisan key:generate

# Run migrations
Write-Host "🗄️  Running migrations..." -ForegroundColor Yellow
docker-compose exec -T app php artisan migrate --force

# Set permissions
Write-Host "🔒 Setting permissions..." -ForegroundColor Yellow
docker-compose exec -T app chmod -R 775 storage bootstrap/cache
docker-compose exec -T app chown -R www-data:www-data storage bootstrap/cache

# Create storage link
Write-Host "🔗 Creating storage link..." -ForegroundColor Yellow
docker-compose exec -T app php artisan storage:link

# Clear caches
Write-Host "🧹 Clearing caches..." -ForegroundColor Yellow
docker-compose exec -T app php artisan config:clear
docker-compose exec -T app php artisan cache:clear

Write-Host ""
Write-Host "✅ Setup Complete!" -ForegroundColor Green
Write-Host "🌐 Your API is running at: http://localhost" -ForegroundColor Cyan
Write-Host ""
docker-compose ps
