<script>
    $(document).ready(function() {
        mapDataToFormUI({'frm_general_settings': '/api/geminiweb2api/general/get'}).done(function() {
            formatTokenizersUI();
            $('.selectpicker').selectpicker('refresh');
        });

        updateServiceControlUI('geminiweb2api');

        function showOutput(text) {
            $('#geminiweb2api_output').show().text(text);
        }

        $("#saveAct").click(function() {
            saveFormToEndpoint(url="/api/geminiweb2api/general/set", formid='frm_general_settings', callback_ok=function() {
                $("#saveAct_progress").addClass("fa fa-spinner fa-pulse");
                ajaxCall(url="/api/geminiweb2api/service/reconfigure", sendData={}, callback=function(data, status) {
                    updateServiceControlUI('geminiweb2api');
                    $("#saveAct_progress").removeClass("fa fa-spinner fa-pulse");
                });
            });
        });

        $("#logAct").click(function() {
            ajaxCall(url="/api/geminiweb2api/service/log", sendData={}, callback=function(data, status) {
                showOutput(data['log'] || 'No log output');
            });
        });
    });
</script>

<div class="content-box">
    <div class="col-md-12">
        <h4>{{ lang._('Service Status') }} <span id="service_status_container"></span></h4>
        <p>{{ lang._('OPNsense plugin for running gemini-web2api-go on the firewall: self-hosted proxy turning the Gemini web app into OpenAI-compatible, native Gemini and MCP endpoints, with configd service control, config.xml settings, syslog and a bundled FreeBSD binary.') }}</p>
    </div>
</div>

<div class="content-box" style="padding-bottom: 1.5em;">
    {{ partial("layout_partials/base_form", ['fields':generalForm,'id':'frm_general_settings']) }}
    <div class="col-md-12">
        <hr />
        <button class="btn btn-primary" id="saveAct" type="button"><b>{{ lang._('Save') }}</b> <i id="saveAct_progress"></i></button>
        <button class="btn btn-default" id="logAct" type="button"><b>{{ lang._('Show Log') }}</b></button>
    </div>
    <div class="col-md-12">
        <pre id="geminiweb2api_output" style="display:none; max-height:360px; overflow:auto; margin-top:1em;"></pre>
    </div>
</div>
