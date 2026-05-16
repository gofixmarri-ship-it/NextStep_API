<?php

declare(strict_types=1);

namespace App\Core;

use App\Middleware\CorsMiddleware;
use App\Middleware\RateLimitMiddleware;
use App\Middleware\SecurityHeadersMiddleware;

final class App
{
    /** @var array<int, array{method:string,path:string,handler:callable,middleware:array}> */
    private array $routes = [];

    public function add(string $method, string $path, callable $handler, array $middleware = []): void
    {
        $this->routes[] = [
            'method' => strtoupper($method),
            'path' => '/' . trim($path, '/'),
            'handler' => $handler,
            'middleware' => $middleware,
        ];
    }

    public function get(string $path, callable $handler, array $middleware = []): void
    {
        $this->add('GET', $path, $handler, $middleware);
    }

    public function post(string $path, callable $handler, array $middleware = []): void
    {
        $this->add('POST', $path, $handler, $middleware);
    }

    public function put(string $path, callable $handler, array $middleware = []): void
    {
        $this->add('PUT', $path, $handler, $middleware);
    }

    public function delete(string $path, callable $handler, array $middleware = []): void
    {
        $this->add('DELETE', $path, $handler, $middleware);
    }

    public function run(): void
    {
        $request = new Request();
        (new SecurityHeadersMiddleware())->handle($request);
        (new CorsMiddleware())->handle($request);
        (new RateLimitMiddleware())->handle($request);

        foreach ($this->routes as $route) {
            $params = $this->match($route['path'], $request->path());
            if ($route['method'] === $request->method() && $params !== null) {
                $request->params = $params;
                foreach ($route['middleware'] as $middleware) {
                    (new $middleware())->handle($request);
                }
                call_user_func($route['handler'], $request);
                return;
            }
        }

        Response::error('Route not found', 404);
    }

    private function match(string $route, string $path): ?array
    {
        $pattern = preg_replace('#\{([a-zA-Z_][a-zA-Z0-9_]*)\}#', '(?P<$1>[^/]+)', $route);
        if (!preg_match('#^' . $pattern . '$#', $path, $matches)) {
            return null;
        }
        return array_filter($matches, is_string(...), ARRAY_FILTER_USE_KEY);
    }
}
