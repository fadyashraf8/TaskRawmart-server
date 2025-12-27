<?php

namespace App\Jobs;

use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class DeleteExpiredPosts implements ShouldQueue
{
    use Queueable;

   
    public function __construct()
    {
        //
    }


    public function handle(): void
    {


         \App\Models\Post::where('created_at', '<', now()->subHours(24))->get()->each->delete();
    }
}