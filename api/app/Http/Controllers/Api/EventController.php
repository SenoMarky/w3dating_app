<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Event;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class EventController extends Controller
{
    /**
     * Get all events
     */
    public function index(Request $request)
    {
        $query = Event::with(['creator.profile', 'participants'])
            ->withCount('participants')
            ->orderBy('datetime', 'asc');

        // Filter upcoming events only
        if ($request->has('upcoming') && $request->upcoming == 'true') {
            $query->where('datetime', '>=', now());
        }

        $events = $query->get()->map(function ($event) use ($request) {
            $user = $request->user();
            $isCreator = $user && $event->user_id == $user->id;
            $hasJoined = $user && $event->hasParticipant($user->id);

            return [
                'id' => $event->id,
                'title' => $event->title,
                'description' => $event->description,
                'image' => $event->image ? url('/storage/events/' . $event->image) : null,
                'datetime' => $event->datetime->toIso8601String(),
                'location' => $event->location,
                'creator' => [
                    'id' => $event->creator->id,
                    'name' => $event->creator->profile->first_name ?? 'Unknown',
                ],
                'participants_count' => $event->participants_count,
                'is_creator' => $isCreator,
                'has_joined' => $hasJoined,
                'created_at' => $event->created_at->toIso8601String(),
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $events,
        ]);
    }

    /**
     * Get event details
     */
    public function show(Request $request, $id)
    {
        $event = Event::with(['creator.profile', 'participants.profile'])
            ->withCount('participants')
            ->findOrFail($id);

        $user = $request->user();
        $isCreator = $user && $event->user_id == $user->id;
        $hasJoined = $user && $event->hasParticipant($user->id);

        return response()->json([
            'success' => true,
            'data' => [
                'id' => $event->id,
                'title' => $event->title,
                'description' => $event->description,
                'image' => $event->image ? url('/storage/events/' . $event->image) : null,
                'datetime' => $event->datetime->toIso8601String(),
                'location' => $event->location,
                'creator' => [
                    'id' => $event->creator->id,
                    'name' => $event->creator->profile->first_name ?? 'Unknown',
                ],
                'participants' => $event->participants->map(function ($participant) {
                    return [
                        'id' => $participant->id,
                        'name' => $participant->profile->first_name ?? 'Unknown',
                    ];
                }),
                'participants_count' => $event->participants_count,
                'is_creator' => $isCreator,
                'has_joined' => $hasJoined,
                'created_at' => $event->created_at->toIso8601String(),
            ],
        ]);
    }

    /**
     * Create new event
     */
    public function store(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:255',
            'description' => 'required|string',
            'image' => 'nullable|image|max:5120', // 5MB max
            'datetime' => 'required|date|after:now',
            'location' => 'required|string|max:255',
        ]);

        $user = $request->user();

        $data = $request->only(['title', 'description', 'datetime', 'location']);
        $data['user_id'] = $user->id;

        // Handle image upload
        if ($request->hasFile('image')) {
            $image = $request->file('image');
            $filename = time() . '_' . uniqid() . '.' . $image->getClientOriginalExtension();
            $image->storeAs('public/events', $filename);
            $data['image'] = $filename;
        }

        $event = Event::create($data);

        return response()->json([
            'success' => true,
            'message' => 'Event created successfully',
            'data' => [
                'id' => $event->id,
                'title' => $event->title,
                'description' => $event->description,
                'image' => $event->image ? url('/storage/events/' . $event->image) : null,
                'datetime' => $event->datetime->toIso8601String(),
                'location' => $event->location,
            ],
        ], 201);
    }

    /**
     * Update event
     */
    public function update(Request $request, $id)
    {
        $event = Event::findOrFail($id);
        $user = $request->user();

        // Check if user is the creator
        if ($event->user_id != $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized. Only the creator can edit this event.',
            ], 403);
        }

        $request->validate([
            'title' => 'sometimes|string|max:255',
            'description' => 'sometimes|string',
            'image' => 'nullable|image|max:5120',
            'datetime' => 'sometimes|date|after:now',
            'location' => 'sometimes|string|max:255',
        ]);

        $data = $request->only(['title', 'description', 'datetime', 'location']);

        // Handle image upload
        if ($request->hasFile('image')) {
            // Delete old image
            if ($event->image) {
                Storage::delete('public/events/' . $event->image);
            }

            $image = $request->file('image');
            $filename = time() . '_' . uniqid() . '.' . $image->getClientOriginalExtension();
            $image->storeAs('public/events', $filename);
            $data['image'] = $filename;
        }

        $event->update($data);

        return response()->json([
            'success' => true,
            'message' => 'Event updated successfully',
            'data' => [
                'id' => $event->id,
                'title' => $event->title,
                'description' => $event->description,
                'image' => $event->image ? url('/storage/events/' . $event->image) : null,
                'datetime' => $event->datetime->toIso8601String(),
                'location' => $event->location,
            ],
        ]);
    }

    /**
     * Delete event
     */
    public function destroy($id)
    {
        $event = Event::findOrFail($id);
        $user = request()->user();

        // Check if user is the creator
        if ($event->user_id != $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized. Only the creator can delete this event.',
            ], 403);
        }

        // Delete image
        if ($event->image) {
            Storage::delete('public/events/' . $event->image);
        }

        $event->delete();

        return response()->json([
            'success' => true,
            'message' => 'Event deleted successfully',
        ]);
    }

    /**
     * Join event
     */
    public function join($id)
    {
        $event = Event::findOrFail($id);
        $user = request()->user();

        // Check if already joined
        if ($event->hasParticipant($user->id)) {
            return response()->json([
                'success' => false,
                'message' => 'You have already joined this event',
            ], 400);
        }

        // Check if user is the creator
        if ($event->user_id == $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'You cannot join your own event',
            ], 400);
        }

        $event->participants()->attach($user->id);

        return response()->json([
            'success' => true,
            'message' => 'Successfully joined the event',
        ]);
    }

    /**
     * Unjoin/cancel join event
     */
    public function unjoin($id)
    {
        $event = Event::findOrFail($id);
        $user = request()->user();

        // Check if joined
        if (!$event->hasParticipant($user->id)) {
            return response()->json([
                'success' => false,
                'message' => 'You have not joined this event',
            ], 400);
        }

        $event->participants()->detach($user->id);

        return response()->json([
            'success' => true,
            'message' => 'Successfully left the event',
        ]);
    }

    /**
     * Get my events (created by me)
     */
    public function myEvents()
    {
        $user = request()->user();
        $events = Event::where('user_id', $user->id)
            ->withCount('participants')
            ->orderBy('datetime', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $events->map(function ($event) {
                return [
                    'id' => $event->id,
                    'title' => $event->title,
                    'description' => $event->description,
                    'image' => $event->image ? url('/storage/events/' . $event->image) : null,
                    'datetime' => $event->datetime->toIso8601String(),
                    'location' => $event->location,
                    'participants_count' => $event->participants_count,
                ];
            }),
        ]);
    }

    /**
     * Get events I joined
     */
    public function joinedEvents()
    {
        $user = request()->user();
        $events = $user->joinedEvents()
            ->with('creator.profile')
            ->withCount('participants')
            ->orderBy('datetime', 'asc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $events->map(function ($event) {
                return [
                    'id' => $event->id,
                    'title' => $event->title,
                    'description' => $event->description,
                    'image' => $event->image ? url('/storage/events/' . $event->image) : null,
                    'datetime' => $event->datetime->toIso8601String(),
                    'location' => $event->location,
                    'creator' => [
                        'id' => $event->creator->id,
                        'name' => $event->creator->profile->first_name ?? 'Unknown',
                    ],
                    'participants_count' => $event->participants_count,
                ];
            }),
        ]);
    }
}
