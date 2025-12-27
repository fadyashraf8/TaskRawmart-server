<?php

namespace App\Http\Controllers;

use App\Models\Comment;
use App\Models\Post;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Gate;

class CommentController extends Controller
{

    public function store(Request $request, $post)
    {
        $request->validate([
            'body' => 'required|string|max:1000',
        ]);

        $postModel = Post::find($post);

        if (!$postModel) {
            return response()->json([
                'status' => 'error',
                'message' => 'Post not found',
            ], 404);
        }

        $comment = $postModel->comments()->create([
            'user_id' => Auth::id(),
            'body' => $request->body,
        ]);

        return response()->json([
            'status' => 'success',
            'message' => 'Comment added successfully',
            'comment' => $comment->load('user'),
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $comment = Comment::find($id);

        if (!$comment) {
            return response()->json([
                'status' => 'error',
                'message' => 'Comment not found',
            ], 404);
        }

        if (Gate::denies('update', $comment)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Unauthorized',
                'errors' => [
                    'auth' => ['You are not authorized to update this comment']
                ]
            ], 403);
        }

        $request->validate([
            'body' => 'required|string|max:1000',
        ]);

        $comment->update([
            'body' => $request->body,
        ]);

        return response()->json([
            'status' => 'success',
            'message' => 'Comment updated successfully',
            'comment' => $comment->fresh()->load('user'),
        ]);
    }

    public function destroy($id)
    {
        $comment = Comment::find($id);

        if (!$comment) {
            return response()->json([
                'status' => 'error',
                'message' => 'Comment not found',
            ], 404);
        }


        if (Gate::denies('delete', $comment)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Unauthorized',
                'errors' => [
                    'auth' => ['You are not authorized to delete this comment']
                ]
            ], 403);
        }

        $comment->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'Comment deleted successfully',
        ]);
    }
}