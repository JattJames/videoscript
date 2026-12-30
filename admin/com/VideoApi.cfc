<cfcomponent output="false" hint="Video provider settings. SQL lives here, not in CFM pages.">

	<cfset variables.dsn = "">
	<cfset variables.dbUser = "">
	<cfset variables.dbPass = "">

	<cffunction name="init" access="public" returntype="any" output="false">
		<cfargument name="dsn" type="string" required="false" default="">
		<cfargument name="dbUser" type="string" required="false" default="">
		<cfargument name="dbPass" type="string" required="false" default="">
		<cfset variables.dsn = len(trim(arguments.dsn)) ? arguments.dsn : (structKeyExists(application, "dsn") ? application.dsn : "videos")>
		<cfset variables.dbUser = len(trim(arguments.dbUser)) ? arguments.dbUser : (structKeyExists(application, "dbUser") ? application.dbUser : "")>
		<cfset variables.dbPass = arguments.dbPass>
		<cfreturn this>
	</cffunction>

	<cffunction name="ensureSchema" access="public" returntype="void" output="false">
		<cfset addColumnIfMissing("video_source", "ALTER TABLE apis ADD COLUMN video_source VARCHAR(20) NOT NULL DEFAULT 'youtube'")>
		<cfset addColumnIfMissing("vimeoAPI", "ALTER TABLE apis ADD COLUMN vimeoAPI VARCHAR(255) DEFAULT NULL")>
		<cfset addColumnIfMissing("dailymotionAPI", "ALTER TABLE apis ADD COLUMN dailymotionAPI VARCHAR(255) DEFAULT NULL")>
	</cffunction>

	<cffunction name="addColumnIfMissing" access="private" returntype="void" output="false">
		<cfargument name="columnName" type="string" required="true">
		<cfargument name="alterSql" type="string" required="true">
		<cfset var q = "">
		<cftry>
			<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				SELECT COUNT(*) AS cnt
				FROM information_schema.COLUMNS
				WHERE TABLE_SCHEMA = DATABASE()
				  AND TABLE_NAME = 'apis'
				  AND COLUMN_NAME = <cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.columnName#">
			</cfquery>
			<cfif q.cnt EQ 0>
				<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
					#preserveSingleQuotes(arguments.alterSql)#
				</cfquery>
			</cfif>
			<cfcatch>
				<cftry>
					<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
						SELECT #arguments.columnName# FROM apis LIMIT 1
					</cfquery>
					<cfcatch>
						<cftry>
							<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
								#preserveSingleQuotes(arguments.alterSql)#
							</cfquery>
							<cfcatch></cfcatch>
						</cftry>
					</cfcatch>
				</cftry>
			</cfcatch>
		</cftry>
	</cffunction>

	<cffunction name="getActiveRow" access="public" returntype="query" output="false">
		<cfset var q = "">
		<cftry>
			<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				SELECT ID, api_label, youtubeAPI, youtubeQuotaDaily, youtubeUsageCount, youtubeUsageDate, active,
					video_source, vimeoAPI, dailymotionAPI
				FROM apis
				WHERE active = 1
				ORDER BY ID
				LIMIT 1
			</cfquery>
			<cfif q.recordCount><cfreturn q></cfif>
			<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				SELECT ID, api_label, youtubeAPI, youtubeQuotaDaily, youtubeUsageCount, youtubeUsageDate, active,
					video_source, vimeoAPI, dailymotionAPI
				FROM apis
				ORDER BY ID
				LIMIT 1
			</cfquery>
			<cfcatch>
				<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
					SELECT ID, youtubeAPI, youtubeQuotaDaily, youtubeUsageCount, youtubeUsageDate
					FROM apis
					ORDER BY ID
					LIMIT 1
				</cfquery>
			</cfcatch>
		</cftry>
		<cfreturn q>
	</cffunction>

	<cffunction name="getSettings" access="public" returntype="struct" output="false">
		<cfset var row = getActiveRow()>
		<cfset var out = {
			id = 0,
			source = "youtube",
			youtubeAPI = "",
			vimeoAPI = "",
			dailymotionAPI = "",
			quota = 10000,
			configured = false,
			label = ""
		}>
		<cfif NOT row.recordCount><cfreturn out></cfif>
		<cfset out.id = row.ID>
		<cfif structKeyExists(row, "video_source") AND len(trim(row.video_source))>
			<cfset out.source = lcase(trim(row.video_source))>
		</cfif>
		<cfif NOT listFindNoCase("youtube,vimeo,dailymotion", out.source)>
			<cfset out.source = "youtube">
		</cfif>
		<cfif structKeyExists(row, "youtubeAPI")><cfset out.youtubeAPI = trim(row.youtubeAPI)></cfif>
		<cfif structKeyExists(row, "vimeoAPI")><cfset out.vimeoAPI = trim(row.vimeoAPI)></cfif>
		<cfif structKeyExists(row, "dailymotionAPI")><cfset out.dailymotionAPI = trim(row.dailymotionAPI)></cfif>
		<cfif structKeyExists(row, "youtubeQuotaDaily")><cfset out.quota = val(row.youtubeQuotaDaily)></cfif>
		<cfif structKeyExists(row, "api_label")><cfset out.label = trim(row.api_label)></cfif>
		<cfset out.configured = isConfigured(out)>
		<cfreturn out>
	</cffunction>

	<cffunction name="isConfigured" access="public" returntype="boolean" output="false">
		<cfargument name="settings" type="struct" required="false">
		<cfset var s = structKeyExists(arguments, "settings") ? arguments.settings : getSettings()>
		<cfset var key = "">
		<cfif s.source EQ "vimeo">
			<cfreturn len(s.vimeoAPI) GT 0>
		</cfif>
		<cfif s.source EQ "dailymotion">
			<!--- Dailymotion public endpoints work without a key; treat a selected source as configured. --->
			<cfreturn true>
		</cfif>
		<cfset key = trim(s.youtubeAPI)>
		<cfreturn len(key) GT 0 AND key NEQ "0" AND key NEQ "put your dummy key -- here">
	</cffunction>

	<cffunction name="listRows" access="public" returntype="query" output="false">
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT ID, api_label, youtubeAPI, youtubeQuotaDaily, youtubeUsageCount, youtubeUsageDate, active,
				video_source, vimeoAPI, dailymotionAPI
			FROM apis
			ORDER BY active DESC, ID
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="saveSettings" access="public" returntype="void" output="false">
		<cfargument name="source" type="string" required="true">
		<cfargument name="youtubeAPI" type="string" required="false" default="">
		<cfargument name="vimeoAPI" type="string" required="false" default="">
		<cfargument name="dailymotionAPI" type="string" required="false" default="">
		<cfargument name="quota" type="numeric" required="false" default="10000">
		<cfargument name="label" type="string" required="false" default="">
		<cfset var src = lcase(trim(arguments.source))>
		<cfset var row = getActiveRow()>
		<cfif NOT listFindNoCase("youtube,vimeo,dailymotion", src)>
			<cfset src = "youtube">
		</cfif>
		<cfif row.recordCount>
			<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				UPDATE apis
				SET video_source = <cfqueryparam cfsqltype="cf_sql_varchar" value="#src#">,
					youtubeAPI = <cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.youtubeAPI)#" null="#NOT len(trim(arguments.youtubeAPI))#">,
					vimeoAPI = <cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.vimeoAPI)#" null="#NOT len(trim(arguments.vimeoAPI))#">,
					dailymotionAPI = <cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.dailymotionAPI)#" null="#NOT len(trim(arguments.dailymotionAPI))#">,
					youtubeQuotaDaily = <cfqueryparam cfsqltype="cf_sql_integer" value="#val(arguments.quota)#">,
					api_label = <cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.label)#" null="#NOT len(trim(arguments.label))#">,
					active = 1
				WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#row.ID#">
			</cfquery>
			<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				UPDATE apis SET active = 0 WHERE ID <> <cfqueryparam cfsqltype="cf_sql_integer" value="#row.ID#">
			</cfquery>
		<cfelse>
			<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				INSERT INTO apis (youtubeAPI, youtubeQuotaDaily, youtubeUsageCount, youtubeUsageDate, active, api_label, video_source, vimeoAPI, dailymotionAPI)
				VALUES (
					<cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.youtubeAPI)#" null="#NOT len(trim(arguments.youtubeAPI))#">,
					<cfqueryparam cfsqltype="cf_sql_integer" value="#val(arguments.quota)#">,
					0, NULL, 1,
					<cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.label)#" null="#NOT len(trim(arguments.label))#">,
					<cfqueryparam cfsqltype="cf_sql_varchar" value="#src#">,
					<cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.vimeoAPI)#" null="#NOT len(trim(arguments.vimeoAPI))#">,
					<cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.dailymotionAPI)#" null="#NOT len(trim(arguments.dailymotionAPI))#">
				)
			</cfquery>
		</cfif>
		<cfset structDelete(application, "youtubeApiKey")>
		<cfset structDelete(application, "_youtubeApiRow")>
		<cfset structDelete(application, "videoSettings")>
	</cffunction>

	<cffunction name="sourceLabel" access="public" returntype="string" output="false">
		<cfargument name="source" type="string" required="false" default="">
		<cfset var src = len(trim(arguments.source)) ? lcase(trim(arguments.source)) : getSettings().source>
		<cfif src EQ "vimeo"><cfreturn "Vimeo"></cfif>
		<cfif src EQ "dailymotion"><cfreturn "Dailymotion"></cfif>
		<cfreturn "YouTube">
	</cffunction>

</cfcomponent>
