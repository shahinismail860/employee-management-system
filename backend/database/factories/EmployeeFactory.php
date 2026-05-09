<?php

namespace Database\Factories;

use App\Models\Employee;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Employee>
 */
class EmployeeFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'name' => fake()->name(),
            'email' => fake()->unique()->safeEmail(),
            'phone' => fake()->phoneNumber(),
            'department' => fake()->randomElement(['IT', 'HR', 'Finance', 'Marketing', 'Sales', 'Operations']),
            'position' => fake()->jobTitle(),
            'salary' => fake()->randomFloat(2, 3000, 15000),
            'joining_date' => fake()->dateTimeBetween('-10 years', 'now'),
            'is_active' => fake()->boolean(80), // 80% chance of being active
            'profile_image' => 'https://ui-avatars.com/api/?name=' . urlencode(fake()->name()),
        ];
    }
}
