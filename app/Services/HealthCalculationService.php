<?php

declare(strict_types=1);

namespace App\Services;

final class HealthCalculationService
{
    private const MULTIPLIERS = [
        'sedentary' => 1.2,
        'light' => 1.375,
        'moderate' => 1.55,
        'active' => 1.725,
        'athlete' => 1.9,
    ];

    public function calculate(array $profile): array
    {
        $heightM = max(0.01, ((float) $profile['height_cm']) / 100);
        $weight = (float) $profile['weight_kg'];
        $age = (int) $profile['age'];
        $gender = strtolower((string) $profile['gender']);
        $heightCm = (float) $profile['height_cm'];

        $bmi = $weight / ($heightM * $heightM);
        $bmr = 10 * $weight + 6.25 * $heightCm - 5 * $age + ($gender === 'female' ? -161 : 5);
        $multiplier = self::MULTIPLIERS[$profile['activity_level'] ?? 'sedentary'] ?? self::MULTIPLIERS['sedentary'];
        $bodyFat = 1.2 * $bmi + 0.23 * $age - 10.8 * ($gender === 'male' ? 1 : 0) - 5.4;
        $waterLiters = $weight * 0.035;

        return [
            'bmi' => round($bmi, 2),
            'bmi_category' => $this->bmiCategory($bmi),
            'bmr' => round($bmr),
            'maintenance_calories' => round($bmr * $multiplier),
            'body_fat_estimate_percent' => round(max(0, $bodyFat), 2),
            'recommended_water_liters' => round($waterLiters, 2),
        ];
    }

    private function bmiCategory(float $bmi): string
    {
        return match (true) {
            $bmi < 18.5 => 'underweight',
            $bmi < 25 => 'normal',
            $bmi < 30 => 'overweight',
            default => 'obese',
        };
    }
}
