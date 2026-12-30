<cfcomponent output="false" hint="Asset manager: register and output CSS/JS in one place.">
	<cfset variables.cssList = []>
	<cfset variables.jsList = []>
	<cfset variables.baseURL = "">
	<cfset variables.addThisPub = "xa-4abf7fdb33a2264d">

	<cffunction name="init" access="public" returntype="any" output="false">
		<cfargument name="baseURL" type="string" required="false" default="">
		<cfset variables.baseURL = reReplace(arguments.baseURL, "([^/])$", "\1/", "one")>
		<cfreturn this>
	</cffunction>

	<cffunction name="setBaseURL" access="public" returntype="void" output="false">
		<cfargument name="baseURL" type="string" required="true">
		<cfset variables.baseURL = reReplace(arguments.baseURL, "([^/])$", "\1/", "one")>
	</cffunction>

	<cffunction name="getBaseURL" access="public" returntype="string" output="false">
		<cfreturn variables.baseURL>
	</cffunction>

	<cffunction name="addCSS" access="public" returntype="void" output="false">
		<cfargument name="href" type="string" required="true">
		<cfargument name="media" type="string" required="false" default="">
		<cfset var i = 0>
		<cfloop from="1" to="#arrayLen(variables.cssList)#" index="i">
			<cfif variables.cssList[i].href EQ arguments.href><cfreturn></cfif>
		</cfloop>
		<cfset arrayAppend(variables.cssList, { href = arguments.href, media = arguments.media })>
	</cffunction>

	<cffunction name="addJS" access="public" returntype="void" output="false">
		<cfargument name="src" type="string" required="true">
		<cfargument name="async" type="boolean" required="false" default="false">
		<cfargument name="defer" type="boolean" required="false" default="false">
		<cfset var i = 0>
		<cfloop from="1" to="#arrayLen(variables.jsList)#" index="i">
			<cfif variables.jsList[i].src EQ arguments.src><cfreturn></cfif>
		</cfloop>
		<cfset arrayAppend(variables.jsList, { src = arguments.src, async = arguments.async, defer = arguments.defer })>
	</cffunction>

	<cffunction name="addDefaultStyles" access="public" returntype="void" output="false" hint="Add app default CSS (style.cfm, style.css).">
		<cfset addCSS(variables.baseURL & "style.cfm")>
		<cfset addCSS(variables.baseURL & "style.css")>
	</cffunction>

	<cffunction name="addBootstrapFamms" access="public" returntype="void" output="false" hint="Bootstrap 5.3.8 + Argon-inspired theme. Local assets only.">
		<cfset addJS(variables.baseURL & "js/theme.js", false, false)>
		<cfset addCSS(variables.baseURL & "frontend/assets/bootstrap/css/bootstrap.min.css")>
		<cfset addCSS(variables.baseURL & "css/theme-bootstrap.css")>
		<cfset addCSS(variables.baseURL & "css/theme-argon.css")>
		<cfset addCSS(variables.baseURL & "css/custom.css")>
		<cfset addJS(variables.baseURL & "frontend/assets/bootstrap/js/bootstrap.bundle.min.js", false, true)>
		<cfif isDefined("session.user") AND structKeyExists(session.user, "id")>
			<cfset addJS(variables.baseURL & "frontend/assets/tinymce/tinymce.min.js", false, true)>
		</cfif>
		<cfset addJS(variables.baseURL & "js/forms.js", false, true)>
		<cfset addJS(variables.baseURL & "js/comments.js", false, true)>
	</cffunction>

	<cffunction name="addAjaxtabs" access="public" returntype="void" output="false" hint="Add custom CSS/JS for provider tabs and playlist fetch.">
		<cfset addCSS(variables.baseURL & "css/custom.css")>
		<cfset addJS(variables.baseURL & "js/custom.js", false, true)>
	</cffunction>

	<cffunction name="addAddThis" access="public" returntype="void" output="false" hint="Add AddThis share widget script.">
		<cfargument name="pubId" type="string" required="false" default="#variables.addThisPub#">
		<cfset addJS("https://s7.addthis.com/js/250/addthis_widget.js?pub=" & arguments.pubId, false, true)>
	</cffunction>

	<cffunction name="getCSS" access="public" returntype="array" output="false">
		<cfreturn variables.cssList>
	</cffunction>

	<cffunction name="getJS" access="public" returntype="array" output="false">
		<cfreturn variables.jsList>
	</cffunction>

	<cffunction name="getAddThisPub" access="public" returntype="string" output="false">
		<cfreturn variables.addThisPub>
	</cffunction>

	<cffunction name="renderHead" access="public" returntype="string" output="false" hint="Output all link and script tags for head.">
		<cfset var out = "">
		<cfset var i = 0>
		<cfloop from="1" to="#arrayLen(variables.cssList)#" index="i">
			<cfset out &= '<link rel="stylesheet" type="text/css" href="' & encodeForHtmlAttribute(variables.cssList[i].href & (find("?", variables.cssList[i].href) ? "&" : "?") & "v=20261230d") & '"' & (len(trim(variables.cssList[i].media)) ? ' media="' & encodeForHtmlAttribute(variables.cssList[i].media) & '"' : "") & ">" & chr(10)>
		</cfloop>
		<cfloop from="1" to="#arrayLen(variables.jsList)#" index="i">
			<cfset out &= '<script type="text/javascript" src="' & encodeForHtmlAttribute(variables.jsList[i].src & (find("?", variables.jsList[i].src) ? "&" : "?") & "v=20261230d") & '"' & (variables.jsList[i].async ? ' async="async"' : "") & (variables.jsList[i].defer ? ' defer="defer"' : "") & "></script>" & chr(10)>
		</cfloop>
		<cfreturn out>
	</cffunction>
</cfcomponent>
