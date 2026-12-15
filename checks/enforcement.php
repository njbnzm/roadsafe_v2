<?php
// Standalone smoke test. No Laravel bootstrap, real HTTP, files or database.
// RoadSafe v2 — Optional. Run php checks/enforcement.php from the repository root. Never load these stubs in Laravel.
namespace Illuminate\Http {
    class Request {
        public function __construct(public $officer) {}
        public function user() { return $this->officer; }
    }
}
namespace Illuminate\Support\Facades {
    class Storage {
        static function disk($name) { return new self; }
        function exists($path) { return true; }
        function get($path) { return '{"databases":{"enforcement":{}}}'; }
    }
    class DB {
        static $opened = false;
        static function connection($name) {
            self::$opened = true;
            throw new \LogicException('Unexpected database access');
        }
    }
}
namespace App\Support {
    class Audit {
        static function log(...$args) {}
    }
}
namespace {
    require __DIR__.'/../web/app/Services/HubApiService.php';
    require __DIR__.'/../web/app/Support/Backups.php';
    function config($name, $default) { return $GLOBALS['enabled']; }
    function abort_unless($ok, $code, ...$args) {
        if (!$ok) throw new RuntimeException('Denied', $code);
    }
    function check($ok, $message) {
        if (!$ok) throw new LogicException($message);
    }
    $hub = new class extends App\Services\HubApiService {
        public function postAction(string $source, string $name, array $params = []): array {
            check($source === 'pg', 'Wrong data source');
            return $params;
        }
    };
    $officer = new class {
        public $account_status = 'Active';
        public $user_id = 'TEST_A';
        public $role = 'police';
        function roleKey() { return $this->role; }
    };
    $request = new Illuminate\Http\Request($officer);
    $files = __DIR__.'/../web/app/Http/Controllers/Police/';
    $controllers = file_get_contents($files.'PatrolController.php').file_get_contents($files.'ViolationController.php');
    preg_match_all("/enforcementAction\\(\\\$request, '([a-z_]+)'/", $controllers, $actions);
    $sql = file_get_contents(__DIR__.'/../database/enforcement_pgsql/06_writes.sql');
    preg_match_all('/CREATE PROCEDURE public\.sp_([a-z_]+)/', $sql, $procedures);
    sort($actions[1]);
    sort($procedures[1]);
    check(count($actions[1]) === 8 && $actions[1] === $procedures[1], 'Action mapping mismatch');
    foreach ($actions[1] as $action) {
        $payload = ['officer_id'=>'TEST_B'];
        if ($action === 'record_violation_evidence') $payload['violation_evidence_id']='VEV001';
        $enabled = false;
        check($hub->enforcementAction($request,$action,$payload) === $payload, 'Legacy payload changed');
        $enabled = true;
        $sent = $hub->enforcementAction($request,$action,$payload + ['actor_id'=>'FORGED']);
        check($sent['actor_id']==='TEST_A' && $sent['officer_id']==='TEST_B', 'Wrong actor');
        check(!isset($sent['violation_evidence_id']), 'Client assigned an evidence ID');
    }
    foreach ([['public','Active'],['police','Suspended']] as [$officer->role,$officer->account_status]) {
        try {
            $hub->enforcementAction($request,'add_enforcement_crew',[]);
            throw new LogicException('Unexpected access');
        } catch (RuntimeException $e) { check($e->getCode()===403, 'Expected 403'); }
    }
    $result = App\Support\Backups::restore('roadsafe-20260101-000000-manual.json');
    check(!Illuminate\Support\Facades\DB::$opened && !$result['restored'] && count($result['failed'])===1, 'Unsafe restore');
    echo "PASS: eight actions, both formats, actor binding, role checks, evidence IDs and restore guard\n";
}
