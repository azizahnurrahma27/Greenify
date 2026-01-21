<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StorePesananRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true; // Allow all authenticated users to create pesanan
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'waktu_pengambilan' => 'required|string',
            'total_harga' => 'required|numeric|min:0',
            'jumlah_pesanan' => 'required|integer|min:1',
            'metode_pembayaran' => 'required|string|in:cash,transfer',
            'detail_pesanan' => 'required|array|min:1',
            'detail_pesanan.*.menu_harian_id' => 'required|exists:menu_harians,id',
            'detail_pesanan.*.jumlah' => 'required|integer|min:1',
            'detail_pesanan.*.catatan' => 'nullable|string',
        ];
    }
}

