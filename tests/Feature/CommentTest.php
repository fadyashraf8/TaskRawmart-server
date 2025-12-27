<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;

class CommentTest extends TestCase
{
    use RefreshDatabase;

    public function test_add_comment()
    {
        $user = \App\Models\User::factory()->create();
        $token = \PHPOpenSourceSaver\JWTAuth\Facades\JWTAuth::fromUser($user);
        $post = \App\Models\Post::create([
            'user_id' => $user->id,
            'title' => 'Post with Comments',
            'body' => 'Body',
        ]);

        $response = $this->withHeaders(['Authorization' => 'Bearer ' . $token])
            ->postJson("/api/posts/{$post->id}/comments", [
                'body' => 'Nice post!',
            ]);

        $response->assertStatus(201)
            ->assertJson([
                'status' => 'success',
                'comment' => [
                    'body' => 'Nice post!',
                ]
            ]);
    }
}
