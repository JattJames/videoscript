<cfcomponent output="false" hint="Languages and translations for site-wide i18n.">
	<cfset variables.dsn = "">
	<cfset variables.dbUser = "">
	<cfset variables.dbPass = "">

	<cffunction name="init" access="public" returntype="any" output="false">
		<cfargument name="dsn" type="string" required="true">
		<cfargument name="dbUser" type="string" required="false" default="">
		<cfargument name="dbPass" type="string" required="false" default="">
		<cfset variables.dsn = arguments.dsn>
		<cfset variables.dbUser = arguments.dbUser>
		<cfset variables.dbPass = arguments.dbPass>
		<cfreturn this>
	</cffunction>

	<cffunction name="addLanguage" access="public" returntype="void" output="false">
		<cfargument name="code" type="string" required="true">
		<cfargument name="name" type="string" required="true">
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			INSERT INTO languages (code, name, is_default, sort_order, active)
			VALUES (
				<cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.code)#">,
				<cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.name)#">,
				0, 0, 1
			)
		</cfquery>
	</cffunction>

	<cffunction name="getLanguages" access="public" returntype="query" output="false">
		<cfargument name="activeOnly" type="boolean" required="false" default="true">
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT id, code, name, is_default, sort_order FROM languages
			<cfif arguments.activeOnly>WHERE active = 1</cfif>
			ORDER BY sort_order ASC, name ASC
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="getDefaultLanguageId" access="public" returntype="numeric" output="false">
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT id FROM languages WHERE is_default = 1 AND active = 1 LIMIT 1
		</cfquery>
		<cfreturn q.recordCount ? q.id : 0>
	</cffunction>

	<cffunction name="getTranslation" access="public" returntype="string" output="false">
		<cfargument name="languageId" type="numeric" required="true">
		<cfargument name="keyName" type="string" required="true">
		<cfargument name="defaultValue" type="string" required="false" default="">
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT value FROM translations WHERE language_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.languageId#"> AND key_name = <cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.keyName#"> LIMIT 1
		</cfquery>
		<cfif q.recordCount AND len(trim(q.value))><cfreturn trim(q.value)></cfif>
		<cfreturn arguments.defaultValue>
	</cffunction>

	<cffunction name="setTranslation" access="public" returntype="void" output="false">
		<cfargument name="languageId" type="numeric" required="true">
		<cfargument name="keyName" type="string" required="true">
		<cfargument name="value" type="string" required="true">
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			INSERT INTO translations (language_id, key_name, value) VALUES (<cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.languageId#">, <cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.keyName#">, <cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.value#">)
			ON DUPLICATE KEY UPDATE value = <cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.value#">, updated_at = NOW()
		</cfquery>
	</cffunction>

	<cffunction name="getAllTranslations" access="public" returntype="query" output="false">
		<cfargument name="languageId" type="numeric" required="false" default="0">
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT t.id, t.language_id, t.key_name, t.value, l.code AS lang_code
			FROM translations t
			INNER JOIN languages l ON l.id = t.language_id
			<cfif arguments.languageId GT 0>WHERE t.language_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.languageId#"></cfif>
			ORDER BY t.language_id, t.key_name
		</cfquery>
		<cfreturn q>
	</cffunction>
</cfcomponent>
