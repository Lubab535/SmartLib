<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateItemRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, array<string>>
     */
    public function rules(): array
    {
        return [
            'category_id' => ['sometimes', 'required', 'integer', 'exists:categories,id'],
            'title' => ['sometimes', 'required', 'string', 'max:200'],
            'author' => ['sometimes', 'required', 'string', 'max:100'],
            'publisher' => ['sometimes', 'required', 'string', 'max:100'],
            'publish_year' => ['sometimes', 'required', 'integer', 'between:1901,2155'],
            'isbn' => ['sometimes', 'required', 'string', 'max:20'],
            'stock' => ['sometimes', 'required', 'integer', 'min:0'],
            'cover' => ['sometimes', 'nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:2048'],
        ];
    }
}
