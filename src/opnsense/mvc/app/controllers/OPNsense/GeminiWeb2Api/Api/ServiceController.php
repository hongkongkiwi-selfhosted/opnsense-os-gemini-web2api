<?php

namespace OPNsense\GeminiWeb2Api\Api;

use OPNsense\Base\ApiMutableServiceControllerBase;
use OPNsense\Core\Backend;

class ServiceController extends ApiMutableServiceControllerBase
{
    protected static $internalServiceClass = '\OPNsense\GeminiWeb2Api\General';
    protected static $internalServiceEnabled = 'enabled';
    protected static $internalServiceTemplate = 'OPNsense/GeminiWeb2Api';
    protected static $internalServiceName = 'geminiweb2api';

    public function logAction()
    {
        $backend = new Backend();
        return ['log' => $backend->configdRun('geminiweb2api log')];
    }
}
