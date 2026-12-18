<?php

function geminiweb2api_enabled()
{
    $model = new \OPNsense\GeminiWeb2Api\General();
    return (string)$model->enabled === '1';
}

function geminiweb2api_services()
{
    $services = [];

    if (!geminiweb2api_enabled()) {
        return $services;
    }

    $services[] = [
        'description' => gettext('Gemini Web2API'),
        'id' => 'geminiweb2api',
        'configd' => [
            'restart' => ['geminiweb2api restart'],
            'start' => ['geminiweb2api start'],
            'stop' => ['geminiweb2api stop'],
            'status' => ['geminiweb2api status'],
        ],
        'name' => 'geminiweb2api',
        'pidfile' => '/var/run/gemini-web2api.pid',
    ];

    return $services;
}
