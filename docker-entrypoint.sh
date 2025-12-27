#!/bin/bash
set -e

echo "🚀 Starting Laravel Application..."

# Wait for MySQL to be ready
echo "⏳ Waiting for MySQL to be ready..."
until php artisan db:monitor --database=mysql 2>/dev/null; do
    echo "   MySQL is unavailable - sleeping"
    sleep 2
done
echo "✅ MySQL is ready!"

# Generate application key if it doesn't exist
if grep -q "APP_KEY=$" .env || ! grep -q "APP_KEY=" .env; then
    echo "🔑 Generating application key..."
    php artisan key:generate --force
    echo "✅ Application key generated!"
fi

# Run migrations
echo "🗄️  Running database migrations..."
php artisan migrate --force
echo "✅ Migrations complete!"

# Set proper permissions
echo "🔒 Setting permissions..."
chmod -R 775 storage bootstrap/cache
chown -R www-data:www-data storage bootstrap/cache
echo "✅ Permissions set!"

# Create storage link if it doesn't exist
if [ ! -L public/storage ]; then
    echo "🔗 Creating storage link..."
    php artisan storage:link
    echo "✅ Storage link created!"
fi

# Clear and cache config
echo "🧹 Optimizing application..."
php artisan config:clear
php artisan config:cache
php artisan route:cache
echo "✅ Optimization complete!"

# Start PHP-FPM
echo "✨ Laravel is ready! Starting PHP-FPM..."
exec php-fpm
