<?php
declare(strict_types=1);

function assertTrue(bool $cond, string $msg): void
{
    if (!$cond) {
        fwrite(STDERR, "FAIL: {$msg}\n");
        exit(1);
    }
}

$root = dirname(__DIR__);

$modelPath = $root . '/src/opnsense/mvc/app/models/OPNsense/GeminiWeb2Api/General.xml';
$model = simplexml_load_file($modelPath);
assertTrue($model !== false, 'General.xml parses');
assertTrue((string)$model->mount === '//OPNsense/GeminiWeb2Api', 'model mount path');
foreach (['enabled', 'port', 'admintoken', 'apikey', 'dbpath'] as $field) {
    assertTrue(isset($model->items->$field), "model field exists: {$field}");
}
assertTrue((string)$model->items->enabled->Default === '0', 'enabled default');
assertTrue((string)$model->items->port->Default === '8083', 'port default');
assertTrue((string)$model->items->dbpath->Default === '/var/db/gemini-web2api/gemini.db', 'dbpath default');

$form = simplexml_load_file($root . '/src/opnsense/mvc/app/controllers/OPNsense/GeminiWeb2Api/forms/general.xml');
assertTrue($form !== false, 'general.xml form parses');
$formIds = [];
foreach ($form->field as $field) {
    $formIds[] = (string)$field->id;
}
foreach (['general.enabled', 'general.port', 'general.admintoken', 'general.apikey', 'general.dbpath'] as $id) {
    assertTrue(in_array($id, $formIds, true), "form field exists: {$id}");
}

$menu = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/GeminiWeb2Api/Menu/Menu.xml');
assertTrue($menu !== false && (string)$menu->Services->GeminiWeb2Api['url'] === '/ui/geminiweb2api/general/index', 'menu URL');
$acl = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/GeminiWeb2Api/ACL/ACL.xml');
assertTrue($acl !== false, 'ACL parses');
$patterns = [];
foreach ($acl->{'page-services-geminiweb2api'}->patterns->pattern as $p) {
    $patterns[] = (string)$p;
}
assertTrue(in_array('ui/geminiweb2api/*', $patterns, true), 'ACL ui pattern');
assertTrue(in_array('api/geminiweb2api/*', $patterns, true), 'ACL api pattern');

$targets = file_get_contents($root . '/src/opnsense/service/templates/OPNsense/GeminiWeb2Api/+TARGETS');
assertTrue(str_contains($targets, 'geminiweb2api:/etc/rc.conf.d/geminiweb2api'), 'template target maps rc.conf');
assertTrue(str_contains($targets, 'env:/usr/local/etc/gemini-web2api/env'), 'template target maps env file');
$template = file_get_contents($root . '/src/opnsense/service/templates/OPNsense/GeminiWeb2Api/geminiweb2api');
foreach (['geminiweb2api_enable', 'geminiweb2api_port', 'geminiweb2api_db'] as $var) {
    assertTrue(str_contains($template, $var), "template emits {$var}");
}
$actions = file_get_contents($root . '/src/opnsense/service/conf/actions.d/actions_geminiweb2api.conf');
foreach (['[start]', '[stop]', '[restart]', '[reload]', '[status]', '[log]'] as $action) {
    assertTrue(str_contains($actions, $action), "action exists: {$action}");
}
$version = json_decode(file_get_contents($root . '/src/opnsense/version/gemini-web2api'), true);
assertTrue(is_array($version) && $version['product_id'] === 'os-gemini-web2api', 'version metadata');

echo "gemini-web2api plugin tests OK\n";
