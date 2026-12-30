<cfcomponent output="false" hint="DB-backed site configuration helpers.">
	<cffunction name="getConfig" access="public" returntype="query" output="false">
		<cfset var q = "">
		<cfquery name="q" datasource="#request.dsn#" username="#request.user#" password="#request.pass#">
			SELECT *
			FROM websitesettings
			ORDER BY site_id ASC
			LIMIT 1
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="getHeaders" access="public" returntype="query" output="false">
		<cfargument name="status" type="any" required="false" default="1">
		<cfset var q = "">
		<cfquery name="q" datasource="#request.dsn#" username="#request.user#" password="#request.pass#">
			SELECT header, headerImage
			FROM displaysettings
			WHERE usethis = <cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.status#">
			ORDER BY displayID ASC
			LIMIT 1
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="getCats" access="public" returntype="query" output="false">
		<cfset var q = "">
		<cfquery name="q" datasource="#request.dsn#" username="#request.user#" password="#request.pass#">
			SELECT catID, catname
			FROM categories
			ORDER BY catname ASC
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="getSubCats" access="public" returntype="query" output="false">
		<cfargument name="catID" type="numeric" required="true">
		<cfargument name="view" type="any" required="false" default="1">
		<cfset var q = "">
		<cfquery name="q" datasource="#request.dsn#" username="#request.user#" password="#request.pass#">
			SELECT subcatID, catID, subcatDesc, status
			FROM subcategories
			WHERE catID = <cfqueryparam cfsqltype="cf_sql_integer" value="#val(arguments.catID)#">
			ORDER BY subcatDesc ASC
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="getTags" access="public" returntype="query" output="false">
		<cfargument name="getmain" type="any" required="false" default="">
		<cfargument name="getrelated" type="any" required="false" default="">
		<cfargument name="tagID" type="any" required="false" default="">
		<cfset var q = "">

		<cfif len(trim(arguments.getmain))>
			<cfquery name="q" datasource="#request.dsn#" username="#request.user#" password="#request.pass#">
				SELECT ID, tagname, parentID, status
				FROM tagging
				WHERE (parentID IS NULL OR parentID = 0)
				ORDER BY tagname ASC
			</cfquery>
			<cfreturn q>
		</cfif>

		<cfif len(trim(arguments.getrelated)) AND isNumeric(arguments.tagID)>
			<cfquery name="q" datasource="#request.dsn#" username="#request.user#" password="#request.pass#">
				SELECT ID, tagname, parentID, status
				FROM tagging
				WHERE parentID = <cfqueryparam cfsqltype="cf_sql_integer" value="#val(arguments.tagID)#">
				ORDER BY tagname ASC
				LIMIT <cfqueryparam cfsqltype="cf_sql_integer" value="#val(arguments.getrelated)#">
			</cfquery>
			<cfreturn q>
		</cfif>

		<cfreturn queryNew("ID,tagname,parentID,status")>
	</cffunction>

	<cffunction name="getSearchTerms" access="public" returntype="query" output="false">
		<cfargument name="searchKeyWord" type="string" required="true">
		<cfset var q = "">
		<cfquery name="q" datasource="#request.dsn#" username="#request.user#" password="#request.pass#">
			SELECT term, count
			FROM search_terms
			WHERE term = <cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.searchKeyWord)#">
			LIMIT 1
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="UpdateSearchTerms" access="public" returntype="void" output="false">
		<cfargument name="searchKeyWord" type="string" required="true">
		<cfquery datasource="#request.dsn#" username="#request.user#" password="#request.pass#">
			UPDATE search_terms
			SET count = count + 1
			WHERE term = <cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.searchKeyWord)#">
		</cfquery>
	</cffunction>

	<cffunction name="insertSearchTerms" access="public" returntype="void" output="false">
		<cfargument name="searchKeyWord" type="string" required="true">
		<cfquery datasource="#request.dsn#" username="#request.user#" password="#request.pass#">
			INSERT INTO search_terms(term, count)
			VALUES (
				<cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.searchKeyWord)#">,
				1
			)
		</cfquery>
	</cffunction>

	<cffunction name="searchfind" access="public" returntype="query" output="false">
		<cfset var q = "">
		<cfquery name="q" datasource="#request.dsn#" username="#request.user#" password="#request.pass#">
			SELECT term, count AS tagCount
			FROM search_terms
			ORDER BY count DESC
			LIMIT 50
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="sefurls" access="public" returntype="struct" output="false">
		<cfargument name="URLList" type="string" required="true">
		<cfset var s = structNew()>
		<cfreturn s>
	</cffunction>
</cfcomponent>
