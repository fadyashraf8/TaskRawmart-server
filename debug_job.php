<?php

use App\Models\Post;
use App\Jobs\DeleteExpiredPosts;

echo "Current Time: " . now()->toDateTimeString() . "\n";
echo "Cutoff Time (1 min ago): " . now()->subMinute()->toDateTimeString() . "\n";

$posts = Post::all();
echo "Total Posts: " . $posts->count() . "\n";

foreach ($posts as $post) {
    echo "Post ID: {$post->id}, Created At: {$post->created_at} - Should Delete: " . ($post->created_at < now()->subMinute() ? 'YES' : 'NO') . "\n";
}

echo "Dispatching Job Sync...\n";
(new DeleteExpiredPosts)->handle();

$remainingPosts = Post::all();
echo "Remaining Posts: " . $remainingPosts->count() . "\n";
