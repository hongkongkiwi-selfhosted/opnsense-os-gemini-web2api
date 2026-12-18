<?php

namespace OPNsense\GeminiWeb2Api;

use OPNsense\Base\IndexController;

class GeneralController extends IndexController
{
    public function indexAction()
    {
        $this->view->pick('OPNsense/GeminiWeb2Api/general');
        $this->view->generalForm = $this->getForm('general');
    }
}
