<cfcomponent output="false" hint="Theme data access for style.cfm.">
	<cffunction name="defaultTheme" access="public" returntype="query" output="false">
		<cfset var q = "">
		<cfset var dsn = (isDefined("request.dsn") ? request.dsn : "")>
		<cfset var u = (isDefined("request.user") ? request.user : "")>
		<cfset var p = (isDefined("request.pass") ? request.pass : "")>

		<cfif NOT len(trim(dsn))>
			<cfreturn queryNew("themename,themebgcolor,themefntcolor,themelnkcolor,themelnkaction,themehvraction,themeMenuColor,themetopcell,themebtmcell,themebrdcolor,themebrdsize,themefoldername,boximagecolorbottom,boximagecolor")>
		</cfif>

		<cfquery name="q" datasource="#dsn#" username="#u#" password="#p#">
			SELECT *
			FROM sitethemes
			WHERE themeddefault IN ('1','Yes','yes','true','True')
			ORDER BY themeid ASC
			LIMIT 1
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="getThemes" access="public" returntype="query" output="false" hint="All themes for user preference or admin.">
		<cfset var dsn = (isDefined("request.dsn") ? request.dsn : "")>
		<cfset var u = (isDefined("request.user") ? request.user : "")>
		<cfset var p = (isDefined("request.pass") ? request.pass : "")>
		<cfset var q = "">
		<cfif NOT len(trim(dsn))>
			<cfreturn queryNew("themeid,themename")>
		</cfif>
		<cfquery name="q" datasource="#dsn#" username="#u#" password="#p#">
			SELECT themeid, themename FROM sitethemes ORDER BY themename
		</cfquery>
		<cfreturn q>
	</cffunction>
</cfcomponent>
