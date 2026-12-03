<?php

namespace Tests\Feature;

use Tests\TestCase;

class ApiDocumentationTest extends TestCase
{
    public function test_api_root_renders_interactive_endpoint_tester_without_authentication(): void
    {
        $response = $this->get('/api');

        $response->assertOk()
            ->assertSee('Endpoint REST API')
            ->assertSee('Bearer token')
            ->assertSee('Kirim request')
            ->assertSee('/api/login')
            ->assertSee('/api/items')
            ->assertSee('multipart/form-data')
            ->assertSee('Admin')
            ->assertSee('Perlu token');
    }
}
