<?php

return [
    // Enable only after the Hub accepts actor_id and generates evidence IDs in PostgreSQL.
    'procedure_contract' => env('ENFORCEMENT_PROCEDURE_CONTRACT', false),
];
