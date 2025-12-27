<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;

class PostTest extends TestCase
{
    use RefreshDatabase;

    public function test_create_post()
    {
        $user = \App\Models\User::factory()->create();
        $token = \PHPOpenSourceSaver\JWTAuth\Facades\JWTAuth::fromUser($user);
        $tag = \App\Models\Tag::create(['name' => 'tech']);

        $response = $this->withHeaders(['Authorization' => 'Bearer ' . $token])
            ->postJson('/api/posts', [
                'title' => 'My First Post',
                'body' => 'This is the body of my first post.',
                'tags' => ['tech'],
            ]);

        $response->assertStatus(201)
            ->assertJson([
                'status' => 'success',
                'post' => [
                    'title' => 'My First Post',
                ]
            ]);
    }

    public function test_update_post_authorized()
    {
        $user = \App\Models\User::factory()->create();
        $token = \PHPOpenSourceSaver\JWTAuth\Facades\JWTAuth::fromUser($user);
        $post = \App\Models\Post::create([
            'user_id' => $user->id,
            'title' => 'Original Title',
            'body' => 'Original Body',
        ]);

        $response = $this->withHeaders(['Authorization' => 'Bearer ' . $token])
            ->putJson("/api/posts/{$post->id}", [
                'title' => 'Updated Title',
            ]);

        $response->assertStatus(200)
            ->assertJson([
                'status' => 'success',
                'post' => [
                    'title' => 'Updated Title',
                ]
            ]);
    }

    public function test_update_post_unauthorized()
    {
        $user = \App\Models\User::factory()->create();
        $otherUser = \App\Models\User::factory()->create();
        $token = \PHPOpenSourceSaver\JWTAuth\Facades\JWTAuth::fromUser($otherUser); 
        $post = \App\Models\Post::create([
            'user_id' => $user->id, 
            'title' => 'Original Title',
            'body' => 'Original Body',
        ]);

        $response = $this->withHeaders(['Authorization' => 'Bearer ' . $token])
            ->putJson("/api/posts/{$post->id}", [
                'title' => 'Hacked Title',
            ]);

        $response->assertStatus(403);
    }

    public function test_delete_post()
    {
        $user = \App\Models\User::factory()->create();
        $token = \PHPOpenSourceSaver\JWTAuth\Facades\JWTAuth::fromUser($user);
        $post = \App\Models\Post::create([
            'user_id' => $user->id,
            'title' => 'To Be Deleted',
            'body' => 'Body',
        ]);

        $response = $this->withHeaders(['Authorization' => 'Bearer ' . $token])
            ->deleteJson("/api/posts/{$post->id}");

        $response->assertStatus(200);
        $this->assertSoftDeleted('posts', ['id' => $post->id]);
    }
}
