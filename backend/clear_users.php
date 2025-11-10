<?php

require __DIR__.'/vendor/autoload.php';

$app = require_once __DIR__.'/bootstrap/app.php';
$app->make(\Illuminate\Contracts\Console\Kernel::class)->bootstrap();

// Delete all payments first (has foreign key to users)
\App\Models\Payment::query()->delete();
echo "✅ All payments deleted\n";

// Delete all users
\App\Models\User::query()->delete();
echo "✅ All users deleted\n";

// Delete all personal access tokens
\DB::table('personal_access_tokens')->delete();
echo "✅ All tokens deleted\n";

echo "✅ Database cleared successfully!\n";
