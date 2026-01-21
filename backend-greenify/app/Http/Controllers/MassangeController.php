<?php

namespace App\Http\Controllers;

use App\Models\Massange;
use App\Http\Requests\StoreMassangeRequest;
use App\Http\Requests\UpdateMassangeRequest;
use Illuminate\Http\Request;

class MassangeController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(Request $request)
    {
        $user = $request->user();
        $pesananId = $request->query('pesanan_id');

        $messages = Massange::where('pesanan_id', $pesananId)
            ->with(['sender', 'receiver'])
            ->orderBy('created_at', 'asc')
            ->get();

        return response()->json($messages);
    }

    /**
     * Show the form for creating a new resource.
     */
    public function create()
    {
        //
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'pesanan_id' => 'required|exists:pesanans,id',
            'receiver_id' => 'required|exists:users,id',
            'message' => 'required|string',
        ]);

        $message = Massange::create([
            'pesanan_id' => $request->pesanan_id,
            'sender_id' => $request->user()->id,
            'receiver_id' => $request->receiver_id,
            'message' => $request->message,
        ]);

        return response()->json($message->load(['sender', 'receiver']), 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(Massange $massange)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Massange $massange)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(UpdateMassangeRequest $request, Massange $massange)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Massange $massange)
    {
        //
    }

    public function markAsRead(Request $request, $id)
    {
        $message = Massange::findOrFail($id);
        
        if ($message->receiver_id === $request->user()->id) {
            $message->update(['read_at' => now()]);
        }

        return response()->json($message);
    }

    public function getUnreadCount(Request $request)
    {
        $count = Massange::where('receiver_id', $request->user()->id)
            ->whereNull('read_at')
            ->count();

        return response()->json(['count' => $count]);
    }
}
