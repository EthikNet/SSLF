<#function getComponnentInfo>
	<#return {"componnentVersion":2, "name":"logHelper", "description":"Helper for debugging", "recommandedNamespace":"logHelper", "version":"0.1.0", "require":[{"value":"site.debug.enabled", "type":"config"}, {"value":"common", "type":"lib"}]}>
</#function>

<#function init>
	<#return "" />
</#function>

<#function registerDefaultHooks()>
	<#local registerComponnentHooks = true>
	<#if registerComponnentHooks>
		${hookHelper.registerHook("afterFooter", "logHelper.displayDebugFunctionMessages", false)}
	</#if>
</#function>

<#function addHeaderScripts()>
	<#return "" />
</#function>

<#function addFooterScripts()>
	<#return "" />
</#function>

<#function isEnabled(level, logger)>
	<#local isEnable = false>
	<#local isEnable = (config.site_debug_enabled)?? && config.site_debug_enabled == "true">
	
	<#-- TODO use Level and logger to check configuration -->
	<#return isEnable>
</#function>

<#-- display debug messages in HTML page. Only displayend if "site.debug.enabled" exist and is "true"
param : message : the message to display (a String)
-->
<#macro debug message...>
	 <@log "DEBUG", "DEFAULT" />
</#macro>

<#-- display debug messages in HTML page. Only displayend if "site.debug.enabled" exist and is "true"
param : lelve : the log level (TRACE=600, DEBUG=500, INFO=400, WARN=300, ERROR=200, FATAL=100)
param : message : the message to display (a String)
-->
<#macro log level logger message... >
	<#local logLevel = "DEBUG">
	<#local logger = "DEFAULT">
	<#local cssClass = "log " + logLevel?lower_case>
	<#if isEnabled(level, logger)>
		<div class="${cssClass}">
		<#if (message?is_hash)>
			<#-- Called using <@macro debug "A message"> OR <@macro debug "first message", "Second message"> OR <@macro debug "first message", ["Second message", "And an other"]> -->
			<#list message as key, value>
				<#if value?is_sequence>
					<#list value as aMessage>
						<p class="${cssClass}"> ${key} = ${aMessage}</p>
					</#list>
				<#else>
					<p class="${cssClass}">${key} = ${value}</p>
				</#if>
			</#list>
		<#elseif (message?is_sequence)>
			<#-- Called using <@macro debug ["A message"]> OR <@macro debug ["first message", "Second message"]> -->
			<#list message as value>
				<#if value?is_sequence>
					<#list value as aMessage>
						<p class="${cssClass}"> ${aMessage}</p>
					</#list>
				<#elseif (value?is_boolean)>
					<p class="${cssClass}">${value?string('yes', 'no')}</p>
				<#else>
					<p class="${cssClass}">${value}</p>
				</#if>
			</#list>
		<#else>
			<p class="${cssClass}"> ${message}</p>
		</#if>
		</div>
	</#if>
</#macro>


<#assign stackedDebugMessage = "">
<#-- allow function to debug. Message are stacked and rendered at the end of the page. -->
<#function stackDebugMessage message>
	<#local strMessage = message>
	<#if !strMessage?is_string && !(common)??>
		<#local strMessage = "LogHelper : !!! message is NOT a string and common module is NOT aviable to transform : the message is lost !!!">
	<#elseif common??>
		<#local strMessage = common.toString(message)>
	</#if>
	<#if !strMessage?is_string>
		<#return "">
	</#if>
	<#assign stackedDebugMessage = stackedDebugMessage + "<br>" + strMessage>
	<#return ""/>
</#function>

<#macro displayDebugFunctionMessages content>
	<@debug stackedDebugMessage />
</#macro>