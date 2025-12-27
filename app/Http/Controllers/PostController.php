<?php

namespace App\Http\Controllers;

use App\Models\Post;
use App\Models\Tag;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Gate;

class PostController extends Controller
{

    public function index()
    {
        $posts = Post::with(['author', 'tags', 'comments.user'])
            ->latest()
            ->paginate(10);
            
        return response()->json([
            'status' => 'success',
            'posts' => $posts,
        ]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:255',
            'body' => 'required|string',
            'tags' => 'required|array|min:1',
            'tags.*' => 'string|max:50',
        ]);

        $post = Auth::user()->posts()->create([
            'title' => $request->title,
            'body' => $request->body,
        ]);

        $tagIds = [];
        foreach ($request->tags as $tagName) {
            $tag = Tag::firstOrCreate(['name' => trim($tagName)]);
            $tagIds[] = $tag->id;
        }

        $post->tags()->attach($tagIds);

        return response()->json([
            'status' => 'success',
            'message' => 'Post created successfully',
            'post' => $post->load(['author', 'tags']),
        ], 201);
    }

    public function show($id)
    {
        $post = Post::with(['author', 'tags', 'comments.user'])->find($id);

        if (!$post) {
            return response()->json([
                'status' => 'error',
                'message' => 'Post not found',
            ], 404);
        }

        return response()->json([
            'status' => 'success',
            'post' => $post,
        ]);
    }

    public function update(Request $request, $id)
    {
        $post = Post::find($id);

        if (!$post) {
            return response()->json([
                'status' => 'error',
                'message' => 'Post not found',
            ], 404);
        }

        if (Gate::denies('update', $post)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Unauthorized',
                'errors' => [
                    'auth' => ['You are not authorized to update this post']
                ]
            ], 403);
        }

        $request->validate([
            'title' => 'sometimes|required|string|max:255',
            'body' => 'sometimes|required|string',
            'tags' => 'sometimes|required|array|min:1',
            'tags.*' => 'string|max:50',
        ]);

        if ($request->has('title') || $request->has('body')) {
            $post->update($request->only(['title', 'body']));
        }

        if ($request->has('tags')) {
            $tagIds = [];
            foreach ($request->tags as $tagName) {
                $tag = Tag::firstOrCreate(['name' => trim($tagName)]);
                $tagIds[] = $tag->id;
            }
            $post->tags()->sync($tagIds);
        }

        return response()->json([
            'status' => 'success',
            'message' => 'Post updated successfully',
            'post' => $post->fresh()->load(['author', 'tags']),
        ]);
    }

    public function destroy($id)
    {
        $post = Post::find($id);

        if (!$post) {
            return response()->json([
                'status' => 'error',
                'message' => 'Post not found',
            ], 404);
        }

        if (Gate::denies('delete', $post)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Unauthorized',
                'errors' => [
                    'auth' => ['You are not authorized to delete this post']
                ]
            ], 403);
        }

        $post->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'Post deleted successfully',
        ]);
    }
}