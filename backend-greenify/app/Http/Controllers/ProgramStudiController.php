<?php

namespace App\Http\Controllers;

use App\Models\ProgramStudi;
use Illuminate\Http\Request;

class ProgramStudiController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $programStudi = ProgramStudi::all();
        return response()->json([
            'success' => true,
            'data' => $programStudi
        ]);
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
            'nama' => 'required|string',
            'jenjang' => 'required|string'
        ]);

        $programStudi = ProgramStudi::create($request->all());
        return response()->json($programStudi, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(ProgramStudi $programStudi)
    {
        return response()->json($programStudi);
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(ProgramStudi $programStudi)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, ProgramStudi $programStudi)
    {
        $request->validate([
            'nama' => 'required|string',
            'jenjang' => 'required|string'
        ]);

        $programStudi->update($request->all());
        return response()->json($programStudi);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(ProgramStudi $programStudi)
    {
        $programStudi->delete();
        return response()->json(null, 204);
    }

    public function search(Request $request)
    {
        $query = $request->get('q');
        $programStudi = ProgramStudi::where('nama', 'like', "%$query%")
            ->orWhere('jenjang', 'like', "%$query%")
            ->get();
        return response()->json($programStudi);
    }
}
