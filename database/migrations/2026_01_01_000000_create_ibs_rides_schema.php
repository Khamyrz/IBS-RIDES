<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! in_array(DB::getDriverName(), ['mysql', 'mariadb'], true)) {
            return;
        }

        $schemaPath = database_path('sql/schema.sql');
        if (! is_file($schemaPath) || ! is_readable($schemaPath)) {
            throw new RuntimeException('Database schema file is missing or unreadable: '.$schemaPath);
        }

        $sql = file_get_contents($schemaPath);
        if ($sql === false) {
            throw new RuntimeException('Failed to read database schema file: '.$schemaPath);
        }

        $statements = $this->parseStatements($sql);

        DB::statement('SET FOREIGN_KEY_CHECKS = 0');
        try {
            foreach ($statements as $statement) {
                DB::unprepared($statement);
            }

            if (Schema::hasTable('users') && ! Schema::hasColumn('users', 'username')) {
                DB::unprepared(
                    'ALTER TABLE users
                     ADD COLUMN username VARCHAR(32) NULL AFTER role_id,
                     ADD UNIQUE KEY uq_users_username (username)'
                );
            }
        } finally {
            DB::statement('SET FOREIGN_KEY_CHECKS = 1');
        }
    }

    public function down(): void
    {
        if (! in_array(DB::getDriverName(), ['mysql', 'mariadb'], true)) {
            return;
        }

        $schemaPath = database_path('sql/schema.sql');
        if (! is_file($schemaPath) || ! is_readable($schemaPath)) {
            return;
        }

        $sql = file_get_contents($schemaPath);
        if ($sql === false) {
            return;
        }

        preg_match_all('/CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+`?([A-Za-z0-9_]+)`?/i', $sql, $matches);
        $tables = array_reverse(array_values(array_unique($matches[1] ?? [])));

        Schema::disableForeignKeyConstraints();
        try {
            foreach ($tables as $table) {
                Schema::dropIfExists($table);
            }
        } finally {
            Schema::enableForeignKeyConstraints();
        }
    }

    /**
     * Split a SQL file into individual executable statements while skipping
     * database-selection statements so migrations always target the configured
     * Laravel connection (both locally and in production).
     *
     * @return list<string>
     */
    private function parseStatements(string $sql): array
    {
        $statements = [];
        $buffer = '';
        $length = strlen($sql);
        $inSingleQuote = false;
        $inDoubleQuote = false;
        $inBacktick = false;
        $inLineComment = false;
        $inBlockComment = false;

        for ($i = 0; $i < $length; $i++) {
            $char = $sql[$i];
            $next = $i + 1 < $length ? $sql[$i + 1] : '';

            if ($inLineComment) {
                if ($char === "\n") {
                    $inLineComment = false;
                    $buffer .= $char;
                }
                continue;
            }

            if ($inBlockComment) {
                if ($char === '*' && $next === '/') {
                    $inBlockComment = false;
                    $i++;
                }
                continue;
            }

            if (! $inSingleQuote && ! $inDoubleQuote && ! $inBacktick) {
                if ($char === '-' && $next === '-') {
                    $afterDash = $i + 2 < $length ? $sql[$i + 2] : '';
                    if ($afterDash === '' || ctype_space($afterDash)) {
                        $inLineComment = true;
                        $i++;
                        continue;
                    }
                }
                if ($char === '#') {
                    $inLineComment = true;
                    continue;
                }
                if ($char === '/' && $next === '*') {
                    $inBlockComment = true;
                    $i++;
                    continue;
                }
            }

            if ($char === "'" && ! $inDoubleQuote && ! $inBacktick) {
                if ($inSingleQuote && $next === "'") {
                    $buffer .= "''";
                    $i++;
                    continue;
                }
                $inSingleQuote = ! $inSingleQuote;
            } elseif ($char === '"' && ! $inSingleQuote && ! $inBacktick) {
                if ($inDoubleQuote && $next === '"') {
                    $buffer .= '""';
                    $i++;
                    continue;
                }
                $inDoubleQuote = ! $inDoubleQuote;
            } elseif ($char === '`' && ! $inSingleQuote && ! $inDoubleQuote) {
                $inBacktick = ! $inBacktick;
            } elseif ($char === '\\' && ($inSingleQuote || $inDoubleQuote) && $next !== '') {
                $buffer .= $char.$next;
                $i++;
                continue;
            }

            if ($char === ';' && ! $inSingleQuote && ! $inDoubleQuote && ! $inBacktick) {
                $trimmed = trim($buffer);
                $buffer = '';
                if ($trimmed !== '' && ! $this->shouldSkipStatement($trimmed)) {
                    $statements[] = $trimmed;
                }
                continue;
            }

            $buffer .= $char;
        }

        $trimmed = trim($buffer);
        if ($trimmed !== '' && ! $this->shouldSkipStatement($trimmed)) {
            $statements[] = $trimmed;
        }

        return $statements;
    }

    private function shouldSkipStatement(string $statement): bool
    {
        return (bool) preg_match(
            '/^(CREATE\s+DATABASE|USE|SET\s+NAMES|SET\s+FOREIGN_KEY_CHECKS)\b/i',
            $statement
        );
    }
};
