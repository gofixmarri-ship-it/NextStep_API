<?php

declare(strict_types=1);

use App\Controllers\AdminController;
use App\Controllers\AuthController;
use App\Controllers\CyclingController;
use App\Controllers\GoalController;
use App\Controllers\HealthController;
use App\Controllers\ReminderController;
use App\Controllers\StepController;
use App\Controllers\TaskController;
use App\Controllers\UserController;
use App\Middleware\AdminMiddleware;
use App\Middleware\AuthMiddleware;

$auth = [AuthMiddleware::class];
$admin = [AuthMiddleware::class, AdminMiddleware::class];

$app->post('/api/auth/register', [new AuthController(), 'register']);
$app->post('/api/auth/login', [new AuthController(), 'login']);
$app->post('/api/auth/logout', [new AuthController(), 'logout'], $auth);
$app->post('/api/auth/refresh', [new AuthController(), 'refresh']);
$app->post('/api/auth/forgot-password', [new AuthController(), 'forgotPassword']);

$app->get('/api/user/profile', [new UserController(), 'profile'], $auth);
$app->put('/api/user/update', [new UserController(), 'update'], $auth);

$app->post('/api/health/profile', [new HealthController(), 'save'], $auth);
$app->get('/api/health/profile', [new HealthController(), 'show'], $auth);
$app->put('/api/health/profile/update', [new HealthController(), 'save'], $auth);
$app->get('/api/health/calculations', [new HealthController(), 'calculations'], $auth);

$app->post('/api/tasks/create', [new TaskController(), 'create'], $auth);
$app->put('/api/tasks/update/{id}', [new TaskController(), 'update'], $auth);
$app->delete('/api/tasks/delete/{id}', [new TaskController(), 'delete'], $auth);
$app->post('/api/tasks/complete/{id}', [new TaskController(), 'complete'], $auth);
$app->get('/api/tasks/list', [new TaskController(), 'list'], $auth);
$app->get('/api/tasks/today', [new TaskController(), 'today'], $auth);
$app->get('/api/tasks/upcoming', [new TaskController(), 'upcoming'], $auth);

$app->post('/api/reminders/create', [new ReminderController(), 'create'], $auth);
$app->get('/api/reminders/list', [new ReminderController(), 'list'], $auth);
$app->put('/api/reminders/update/{id}', [new ReminderController(), 'update'], $auth);
$app->delete('/api/reminders/delete/{id}', [new ReminderController(), 'delete'], $auth);

$app->post('/api/cycling/start', [new CyclingController(), 'start'], $auth);
$app->post('/api/cycling/location', [new CyclingController(), 'location'], $auth);
$app->post('/api/cycling/stop', [new CyclingController(), 'stop'], $auth);
$app->get('/api/cycling/history', [new CyclingController(), 'history'], $auth);
$app->get('/api/cycling/details/{ride_id}', [new CyclingController(), 'details'], $auth);

$app->post('/api/steps/sync', [new StepController(), 'sync'], $auth);
$app->get('/api/steps/today', [new StepController(), 'today'], $auth);
$app->get('/api/steps/weekly', [new StepController(), 'weekly'], $auth);
$app->get('/api/steps/monthly', [new StepController(), 'monthly'], $auth);

$app->post('/api/goals/create', [new GoalController(), 'create'], $auth);
$app->put('/api/goals/update/{id}', [new GoalController(), 'update'], $auth);
$app->get('/api/goals/list', [new GoalController(), 'list'], $auth);
$app->get('/api/goals/progress', [new GoalController(), 'progress'], $auth);

$app->get('/api/admin/users', [new AdminController(), 'users'], $admin);
$app->get('/api/admin/statistics', [new AdminController(), 'statistics'], $admin);
$app->get('/api/admin/tasks', [new AdminController(), 'tasks'], $admin);
$app->get('/api/admin/rides', [new AdminController(), 'rides'], $admin);
