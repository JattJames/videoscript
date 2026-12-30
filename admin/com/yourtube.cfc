<cfcomponent output="false" hint="YouTube Data API v3 — merged client + wrapper. API key read from application.youtubeApiKey.">

    <cfset variables.baseUrl           = "https://www.googleapis.com/youtube/v3/">
    <cfset variables.categoryMap       = structNew()>
    <cfset variables.categoryMapLoaded = false>
    <cfset variables.debugLog          = []>

    <!--- ─────────────────────────────────────────────────────────────────
          INIT
    ───────────────────────────────────────────────────────────────────── --->
    <cffunction name="init" access="public" returntype="any" output="false">
        <cfargument name="dsn"    type="string" required="false" default="">
        <cfargument name="dbUser" type="string" required="false" default="">
        <cfargument name="dbPass" type="string" required="false" default="">

        <cfset variables.dsn    = len(trim(arguments.dsn))    ? arguments.dsn    : (isDefined("application.dsn")    ? application.dsn    : "")>
        <cfset variables.dbUser = len(trim(arguments.dbUser)) ? arguments.dbUser : (isDefined("application.dbUser") ? application.dbUser : "")>
        <cfset variables.dbPass = len(trim(arguments.dbPass)) ? arguments.dbPass : (isDefined("application.dbPass") ? application.dbPass : "")>

        <cfreturn this>
    </cffunction>

    <!--- ─────────────────────────────────────────────────────────────────
          DEBUG LOGGER
    ───────────────────────────────────────────────────────────────────── --->
    <cffunction name="logEntry" access="private" returntype="void" output="false">
        <cfargument name="level"    type="string" required="true">  <!--- INFO / WARN / ERROR / SUCCESS --->
        <cfargument name="message"  type="string" required="true">
        <cfargument name="detail"   type="string" required="false" default="">
        <cfargument name="url"      type="string" required="false" default="">

        <cfset var entry = {
            ts      = now(),
            level   = ucase(trim(arguments.level)),
            message = arguments.message,
            detail  = arguments.detail,
            url     = arguments.url
        }>
        <cfset arrayAppend(variables.debugLog, entry)>

        <!--- Also mirror to request scope so test page can always read it --->
        <cfif NOT isDefined("request.youtubeDebugLog") OR NOT isArray(request.youtubeDebugLog)>
            <cfset request.youtubeDebugLog = []>
        </cfif>
        <cfset arrayAppend(request.youtubeDebugLog, entry)>
    </cffunction>

    <!--- Public accessor so test page can dump the log --->
    <cffunction name="getDebugLog" access="public" returntype="array" output="false">
        <cfreturn variables.debugLog>
    </cffunction>

    <cffunction name="clearDebugLog" access="public" returntype="void" output="false">
        <cfset variables.debugLog = []>
        <cfset request.youtubeDebugLog = []>
    </cffunction>

    <!--- ─────────────────────────────────────────────────────────────────
          API KEY RESOLUTION
          Priority: application.youtubeApiKey → DB
    ───────────────────────────────────────────────────────────────────── --->
    <cffunction name="getApiKey" access="public" returntype="string" output="false">

        <cfif isDefined("application.youtubeApiKey") AND len(trim(application.youtubeApiKey)) AND trim(application.youtubeApiKey) NEQ "0" AND trim(application.youtubeApiKey) NEQ "put your dummy key -- here">
            <cfset logEntry("INFO", "API key resolved from application scope")>
            <cfreturn trim(application.youtubeApiKey)>
        </cfif>

        <cfif NOT len(trim(variables.dsn))>
            <cfset logEntry("ERROR", "API key missing", "No application.youtubeApiKey and no DSN configured")>
            <cfthrow type="YouTubeQuotaExceeded"
                     message="YouTube API key missing"
                     detail="Set application.youtubeApiKey in Application.cfc or configure a DSN.">
        </cfif>

        <cfset var row = getApiRow()>

        <cfif row.recordCount EQ 0 OR NOT len(trim(row.youtubeAPI)) OR trim(row.youtubeAPI) EQ "0" OR trim(row.youtubeAPI) EQ "put your dummy key -- here">
            <cfset logEntry("ERROR", "API key missing from DB", "apis table returned no valid key")>
            <cfthrow type="YouTubeQuotaExceeded"
                     message="YouTube API key missing"
                     detail="Set your key in Admin > YouTube API settings.">
        </cfif>

        <cfset application.youtubeApiKey = trim(row.youtubeAPI)>
        <cfset logEntry("INFO", "API key loaded from DB and cached to application scope")>
        <cfreturn application.youtubeApiKey>
    </cffunction>

    <!--- ─────────────────────────────────────────────────────────────────
          DB ROW — cached in request + application scope
    ───────────────────────────────────────────────────────────────────── --->
    <cffunction name="getApiRow" access="private" returntype="query" output="false">
        <cfset var q = "">

        <cfif isDefined("request._youtubeApiRow") AND isQuery(request._youtubeApiRow)>
            <cfreturn request._youtubeApiRow>
        </cfif>
        <cfif isDefined("application._youtubeApiRow") AND isQuery(application._youtubeApiRow)>
            <cfset request._youtubeApiRow = application._youtubeApiRow>
            <cfreturn request._youtubeApiRow>
        </cfif>

        <cftry>
            <cfquery name="q" datasource="#variables.dsn#"
                     username="#variables.dbUser#" password="#variables.dbPass#">
                SELECT ID, youtubeAPI, youtubeQuotaDaily,
                       youtubeUsageCount, youtubeUsageDate
                FROM   apis WHERE active = 1 LIMIT 1
            </cfquery>
            <cfcatch>
                <cfquery name="q" datasource="#variables.dsn#"
                         username="#variables.dbUser#" password="#variables.dbPass#">
                    SELECT ID, youtubeAPI FROM apis WHERE active = 1 LIMIT 1
                </cfquery>
                <cfif q.recordCount AND NOT listFindNoCase(queryColumnList(q), "youtubeQuotaDaily")>
                    <cfset queryAddColumn(q, "youtubeQuotaDaily", "integer", [0])>
                    <cfset queryAddColumn(q, "youtubeUsageCount", "integer", [0])>
                    <cfset queryAddColumn(q, "youtubeUsageDate",  "date",    [createDate(1900,1,1)])>
                </cfif>
            </cfcatch>
        </cftry>

        <cfif q.recordCount EQ 0>
            <cftry>
                <cfquery name="q" datasource="#variables.dsn#"
                         username="#variables.dbUser#" password="#variables.dbPass#">
                    SELECT ID, youtubeAPI, youtubeQuotaDaily,
                           youtubeUsageCount, youtubeUsageDate
                    FROM   apis WHERE ID = 1 LIMIT 1
                </cfquery>
                <cfcatch>
                    <cfquery name="q" datasource="#variables.dsn#"
                             username="#variables.dbUser#" password="#variables.dbPass#">
                        SELECT ID, youtubeAPI FROM apis WHERE ID = 1 LIMIT 1
                    </cfquery>
                    <cfif q.recordCount AND NOT listFindNoCase(queryColumnList(q), "youtubeQuotaDaily")>
                        <cfset queryAddColumn(q, "youtubeQuotaDaily", "integer", [0])>
                        <cfset queryAddColumn(q, "youtubeUsageCount", "integer", [0])>
                        <cfset queryAddColumn(q, "youtubeUsageDate",  "date",    [createDate(1900,1,1)])>
                    </cfif>
                </cfcatch>
            </cftry>
        </cfif>

        <cfset request._youtubeApiRow     = q>
        <cfset application._youtubeApiRow = q>
        <cfreturn q>
    </cffunction>

    <!--- ─────────────────────────────────────────────────────────────────
          QUOTA TRACKING
    ───────────────────────────────────────────────────────────────────── --->
    <!--- ─────────────────────────────────────────────────────────────────
      QUOTA TRACKING
───────────────────────────────────────────────────────────────────── --->
	<cffunction name="checkAndIncrementQuota" access="private" returntype="boolean" output="false">
		<cfset var row       = getApiRow()>
		<cfset var quota     = 0>
		<cfset var usage     = 0>
		<cfset var today     = createDate(year(now()), month(now()), day(now()))>
		<cfset var rowId     = 0>
		<cfset var usageDate = "">

		<!--- No DB row = no quota enforcement --->
		<cfif row.recordCount EQ 0><cfreturn true></cfif>

		<cfset rowId = val(row.ID)>
		<cfset quota = val(row.youtubeQuotaDaily)>
		<cfif quota EQ 0><cfreturn true></cfif>

		<!--- Reset count if it's a new day --->
		<cfif isDefined("row.youtubeUsageDate") AND isDate(row.youtubeUsageDate)>
			<cfset usageDate = createDate(
				year(row.youtubeUsageDate),
				month(row.youtubeUsageDate),
				day(row.youtubeUsageDate)
			)>
			<cfif usageDate LT today>
				<!--- New day — reset counter --->
				<cfquery datasource="#variables.dsn#"
						username="#variables.dbUser#" password="#variables.dbPass#">
					UPDATE apis
					SET    youtubeUsageCount = 0,
						youtubeUsageDate  = <cfqueryparam cfsqltype="cf_sql_date" value="#today#">
					WHERE  ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#rowId#">
				</cfquery>
				<cfset usage = 0>
				<!--- Bust the cached row so next call re-reads fresh --->
				<cfset structDelete(application, "_youtubeApiRow")>
				<cfset structDelete(request, "_youtubeApiRow")>
				<cfset logEntry("INFO", "Quota reset for new day", "Date was: #usageDate#")>
			<cfelse>
				<cfset usage = val(row.youtubeUsageCount)>
			</cfif>
		<cfelse>
			<cfset usage = 0>
		</cfif>

		<!--- Check limit — block if AT limit --->
		<cfif usage GTE quota>
			<cfif isDefined("request")><cfset request.youtubeLimitExceeded = true></cfif>
			<cfset logEntry("WARN", "Daily quota exceeded", "Usage: #usage# / Limit: #quota#")>
			<cfreturn false>
		</cfif>

		<!--- Increment usage --->
		<cfquery datasource="#variables.dsn#"
				username="#variables.dbUser#" password="#variables.dbPass#">
			UPDATE apis
			SET    youtubeUsageCount = COALESCE(youtubeUsageCount, 0) + 1,
				youtubeUsageDate  = <cfqueryparam cfsqltype="cf_sql_date" value="#today#">
			WHERE  ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#rowId#">
		</cfquery>

		<!--- Bust cache so next getQuotaStatus() reads fresh from DB --->
		<cfset structDelete(application, "_youtubeApiRow")>
		<cfset structDelete(request, "_youtubeApiRow")>

		<cfreturn true>
	</cffunction>

	<!--- ─────────────────────────────────────────────────────────────────
		PUBLIC: QUOTA STATUS
		Returns struct with all quota info for UI display
	───────────────────────────────────────────────────────────────────── --->
	<cffunction name="getQuotaStatus" access="public" returntype="struct" output="false">
		<!--- Always read fresh from DB — bust cache first --->
		<cfset structDelete(application, "_youtubeApiRow")>
		<cfset structDelete(request, "_youtubeApiRow")>

		<cfset var row    = getApiRow()>
		<cfset var out    = {
			quota       = 0,
			used        = 0,
			remaining   = 0,
			percent     = 0,
			isExceeded  = false,
			isWarning   = false,   <!--- >= 80% --->
			isDanger    = false,   <!--- >= 90% --->
			resetDate   = "",
			color       = "success",
			label       = "OK"
		}>

		<cfif row.recordCount EQ 0><cfreturn out></cfif>

		<cfset var today    = createDate(year(now()), month(now()), day(now()))>
		<cfset var quota    = val(row.youtubeQuotaDaily)>
		<cfset var usage    = 0>
		<cfset var usageDate = "">

		<!--- Check if it's a new day — if so usage is effectively 0 --->
		<cfif isDefined("row.youtubeUsageDate") AND isDate(row.youtubeUsageDate)>
			<cfset usageDate = createDate(
				year(row.youtubeUsageDate),
				month(row.youtubeUsageDate),
				day(row.youtubeUsageDate)
			)>
			<cfif usageDate LT today>
				<cfset usage = 0>
			<cfelse>
				<cfset usage = val(row.youtubeUsageCount)>
			</cfif>
		</cfif>

		<cfset var pct       = (quota GT 0 ? int((usage / quota) * 100) : 0)>
		<cfset var remaining = max(0, quota - usage)>
		<cfset var color     = "success">
		<cfset var label     = "Good">

		<cfif pct GTE 100>
			<cfset color = "danger">
			<cfset label = "Limit Reached">
		<cfelseif pct GTE 90>
			<cfset color = "danger">
			<cfset label = "Critical">
		<cfelseif pct GTE 80>
			<cfset color = "warning">
			<cfset label = "Warning">
		<cfelseif pct GTE 60>
			<cfset color = "info">
			<cfset label = "Moderate">
		</cfif>

		<cfset out.quota      = quota>
		<cfset out.used       = usage>
		<cfset out.remaining  = remaining>
		<cfset out.percent    = pct>
		<cfset out.isExceeded = (usage GTE quota AND quota GT 0)>
		<cfset out.isWarning  = (pct GTE 80 AND pct LT 90)>
		<cfset out.isDanger   = (pct GTE 90)>
		<cfset out.color      = color>
		<cfset out.label      = label>
		<cfset out.resetDate  = dateFormat(dateAdd("d", 1, today), "mmm dd, yyyy")>

		<cfreturn out>
	</cffunction>

    <!--- ─────────────────────────────────────────────────────────────────
          QUERY STRING BUILDER
          *** KEY FIX: use array of name=value strings, NOT a struct ***
          Structs get uppercased by Lucee. We build the QS manually
          using string concatenation so casing is 100% controlled.
    ───────────────────────────────────────────────────────────────────── --->
    <cffunction name="buildUrl" access="private" returntype="string" output="false">
        <cfargument name="endpoint" type="string" required="true">
        <cfargument name="pairs"    type="array"  required="true">
        <!---
            pairs = array of structs: [ { name="part", value="snippet" }, ... ]
            key= is ALWAYS injected first automatically.
        --->
        <cfset var apiKey = getApiKey()>
        <cfset var qs     = "key=" & encodeForUrl(apiKey)>
        <cfset var i      = 0>
        <cfset var p      = "">

        <cfloop from="1" to="#arrayLen(arguments.pairs)#" index="i">
            <cfset p = arguments.pairs[i]>
            <cfif isStruct(p)
                  AND structKeyExists(p, "name")
                  AND structKeyExists(p, "value")
                  AND isSimpleValue(p.value)
                  AND len(trim(p.value))>
                <cfset qs &= "&" & encodeForUrl(trim(p.name)) & "=" & encodeForUrl(trim(p.value))>
            </cfif>
        </cfloop>

        <cfreturn variables.baseUrl & trim(arguments.endpoint) & "?" & qs>
    </cffunction>

    <!--- ─────────────────────────────────────────────────────────────────
          HTTP GET
    ───────────────────────────────────────────────────────────────────── --->
    <cffunction name="apiGet" access="private" returntype="struct" output="false">
        <cfargument name="endpoint" type="string" required="true">
        <cfargument name="pairs"    type="array"  required="true">

        <cfif NOT checkAndIncrementQuota()>
            <cfif isDefined("request")><cfset request.youtubeLimitExceeded = true></cfif>
            <cfthrow type="YouTubeQuotaExceeded" message="YouTube API daily limit exceeded">
        </cfif>

        <cfset var fullUrl    = buildUrl(arguments.endpoint, arguments.pairs)>
        <cfset var httpResult = "">
        <cfset var statusCode = "">
        <cfset var body       = "">

        <!--- Log the outgoing request --->
        <cfset logEntry("INFO", "API Request → #ucase(arguments.endpoint)#", "", fullUrl)>

        <cfhttp method="GET" url="#fullUrl#" result="httpResult"
                charset="utf-8" timeout="30">
            <cfhttpparam type="header" name="User-Agent"
                value="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36">
            <cfhttpparam type="header" name="Accept" value="application/json">
        </cfhttp>

        <cfset statusCode = (isDefined("httpResult.statusCode") ? httpResult.statusCode : "000 Unknown")>
        <cfset body       = (isDefined("httpResult.fileContent") ? httpResult.fileContent : "")>

        <cfif left(statusCode, 3) EQ "200">
            <cfset logEntry("SUCCESS", "API Response 200 OK — #ucase(arguments.endpoint)#", "#left(body,100)#...", fullUrl)>
            <cfreturn deserializeJSON(body)>
        </cfif>

        <!--- Log failure with full details --->
        <cfset logEntry("ERROR",
            "API FAILED — #ucase(arguments.endpoint)# — HTTP #statusCode#",
            body,
            fullUrl
        )>

        <cfif findNoCase("quotaExceeded", body) OR left(statusCode, 3) EQ "403">
            <cfif isDefined("request")><cfset request.youtubeLimitExceeded = true></cfif>
            <cfthrow type="YouTubeQuotaExceeded"
                     message="YouTube API quota or access denied"
                     detail="#left(body, 500)#">
        </cfif>

        <cfthrow message="YouTube API request failed"
                 detail="Endpoint: #arguments.endpoint#; Status: #statusCode#; Body: #left(body, 2000)#">
    </cffunction>

    <!--- Safe wrapper - swallows quota errors --->
    <cffunction name="safeGet" access="private" returntype="struct" output="false">
        <cfargument name="endpoint" type="string" required="true">
        <cfargument name="pairs"    type="array"  required="true">
        <cftry>
            <cfreturn apiGet(arguments.endpoint, arguments.pairs)>
            <cfcatch type="YouTubeQuotaExceeded">
                <cfif isDefined("request")><cfset request.youtubeLimitExceeded = true></cfif>
                <cfreturn { items=[], pageInfo={ totalResults=0 } }>
            </cfcatch>
        </cftry>
    </cffunction>

    <!--- ─────────────────────────────────────────────────────────────────
          UTILITIES
    ───────────────────────────────────────────────────────────────────── --->
    <cffunction name="toIsoUtc" access="private" returntype="string" output="false">
        <cfargument name="dt" type="date" required="true">
        <cfreturn dateTimeFormat(dateConvert("local2utc", arguments.dt), "yyyy-mm-dd'T'HH:nn:ss'Z'")>
    </cffunction>

    <cffunction name="publishedAfterForTime" access="private" returntype="string" output="false">
        <cfargument name="time" type="string" required="false" default="">
        <cfset var t = lcase(trim(arguments.time))>
        <cfif t EQ "today">      <cfreturn toIsoUtc(dateAdd("d", -1, now()))></cfif>
        <cfif t EQ "this_week">  <cfreturn toIsoUtc(dateAdd("d", -7, now()))></cfif>
        <cfif t EQ "this_month"> <cfreturn toIsoUtc(dateAdd("m", -1, now()))></cfif>
        <cfreturn "">
    </cffunction>

    <cffunction name="durationToSeconds" access="private" returntype="numeric" output="false">
        <cfargument name="iso" type="string" required="false" default="">
        <cfset var s   = ucase(trim(arguments.iso))>
        <cfset var mh  = reFind("([0-9]+)H", s, 1, true)>
        <cfset var mm  = reFind("([0-9]+)M", s, 1, true)>
        <cfset var ms  = reFind("([0-9]+)S", s, 1, true)>
        <cfset var h   = (mh.len[1] GT 0 ? val(mid(s, mh.pos[2], mh.len[2])) : 0)>
        <cfset var m   = (mm.len[1] GT 0 ? val(mid(s, mm.pos[2], mm.len[2])) : 0)>
        <cfset var sec = (ms.len[1] GT 0 ? val(mid(s, ms.pos[2], ms.len[2])) : 0)>
        <cfreturn (h * 3600) + (m * 60) + sec>
    </cffunction>

    <cffunction name="secondsToHms" access="public" returntype="string" output="false">
        <cfargument name="seconds" type="numeric" required="true">
        <cfset var s = val(arguments.seconds)>
        <cfset var h = int(s / 3600)>
        <cfset var m = int((s mod 3600) / 60)>
        <cfset var r = s mod 60>
        <cfif h GT 0><cfreturn "#h#:#numberFormat(m,'09')#:#numberFormat(r,'09')#"></cfif>
        <cfreturn "#m#:#numberFormat(r,'09')#">
    </cffunction>

    <cffunction name="bestThumbnail" access="private" returntype="struct" output="false">
        <cfargument name="thumbs" type="struct" required="false" default="#structNew()#">
        <cfif structKeyExists(arguments.thumbs, "maxres")>   <cfreturn arguments.thumbs.maxres></cfif>
        <cfif structKeyExists(arguments.thumbs, "standard")> <cfreturn arguments.thumbs.standard></cfif>
        <cfif structKeyExists(arguments.thumbs, "high")>     <cfreturn arguments.thumbs.high></cfif>
        <cfif structKeyExists(arguments.thumbs, "medium")>   <cfreturn arguments.thumbs.medium></cfif>
        <cfif structKeyExists(arguments.thumbs, "default")>  <cfreturn arguments.thumbs.default></cfif>
        <cfreturn structNew()>
    </cffunction>

    <cffunction name="ensureCategoryMap" access="private" returntype="void" output="false">
        <cfargument name="regionCode" type="string" required="false" default="US">
        <cfset var resp = "">
        <cfset var i    = 0>
        <cfif variables.categoryMapLoaded><cfreturn></cfif>
        <cfset resp = safeGet("videoCategories", [
            { name="part",       value="snippet" },
            { name="regionCode", value=arguments.regionCode }
        ])>
        <cfif structKeyExists(resp, "items")>
            <cfloop from="1" to="#arrayLen(resp.items)#" index="i">
                <cfif structKeyExists(resp.items[i], "id")
                      AND structKeyExists(resp.items[i], "snippet")
                      AND structKeyExists(resp.items[i].snippet, "title")>
                    <cfset variables.categoryMap[ resp.items[i].id ] = resp.items[i].snippet.title>
                </cfif>
            </cfloop>
        </cfif>
        <cfset variables.categoryMapLoaded = true>
    </cffunction>

    <cffunction name="categoryNameForId" access="private" returntype="string" output="false">
        <cfargument name="categoryId" type="string" required="true">
        <cfset ensureCategoryMap()>
        <cfif structKeyExists(variables.categoryMap, arguments.categoryId)>
            <cfreturn variables.categoryMap[arguments.categoryId]>
        </cfif>
        <cfreturn arguments.categoryId>
    </cffunction>

    <!--- ─────────────────────────────────────────────────────────────────
          QUERY BUILDER
    ───────────────────────────────────────────────────────────────────── --->
    <cffunction name="newVideoQuery" access="private" returntype="query" output="false">
        <cfreturn queryNew(
            "ID,title,thumbnail_url,thumbnail_width,thumbnail_height,author,authorurl,averagerating,numratings,viewcount,duration,durationFormatted,categories,commentsurl,keywords,published,updated,description,content,numcomments,total",
            "varchar,varchar,varchar,integer,integer,varchar,varchar,decimal,integer,varchar,integer,varchar,varchar,varchar,varchar,varchar,varchar,varchar,varchar,integer,integer"
        )>
    </cffunction>

    <!--- *** KEY FIX: id= not ID= *** --->
    <cffunction name="videosByIds" access="private" returntype="struct" output="false">
        <cfargument name="ids" type="string" required="true">
        <cfreturn safeGet("videos", [
            { name="part",       value="snippet,contentDetails,statistics" },
            { name="id",         value=arguments.ids },
            { name="maxResults", value="50" }
        ])>
    </cffunction>

    <cffunction name="buildVideoQueryFromItems" access="private" returntype="query" output="false">
        <cfargument name="items" type="array"   required="true">
        <cfargument name="total" type="numeric" required="false" default="0">
        <cfset var q        = newVideoQuery()>
        <cfset var i        = 0>
        <cfset var it       = "">
        <cfset var snippet  = "">
        <cfset var stats    = "">
        <cfset var cd       = "">
        <cfset var thumb    = "">
        <cfset var keywords = "">
        <cfset var dur      = 0>

        <cfloop from="1" to="#arrayLen(arguments.items)#" index="i">
            <cfset it      = arguments.items[i]>
            <cfset snippet = (structKeyExists(it, "snippet")        ? it.snippet        : structNew())>
            <cfset stats   = (structKeyExists(it, "statistics")     ? it.statistics     : structNew())>
            <cfset cd      = (structKeyExists(it, "contentDetails") ? it.contentDetails : structNew())>
            <cfset thumb   = (structKeyExists(snippet, "thumbnails") ? bestThumbnail(snippet.thumbnails) : structNew())>
            <cfset keywords = "">
            <cfif structKeyExists(snippet, "tags") AND isArray(snippet.tags)>
                <cfset keywords = arrayToList(snippet.tags, ",")>
            </cfif>
            <cfset dur = (structKeyExists(cd, "duration") ? durationToSeconds(cd.duration) : 0)>

            <cfset queryAddRow(q)>
            <cfset querySetCell(q, "ID",                (structKeyExists(it, "id")                  ? it.id                        : ""),   q.recordCount)>
            <cfset querySetCell(q, "title",             (structKeyExists(snippet, "title")           ? snippet.title                : ""),   q.recordCount)>
            <cfset querySetCell(q, "thumbnail_url",     (structKeyExists(thumb, "url")               ? thumb.url                    : ""),   q.recordCount)>
            <cfset querySetCell(q, "thumbnail_width",   (structKeyExists(thumb, "width")             ? val(thumb.width)             : 0),    q.recordCount)>
            <cfset querySetCell(q, "thumbnail_height",  (structKeyExists(thumb, "height")            ? val(thumb.height)            : 0),    q.recordCount)>
            <cfset querySetCell(q, "author",            (structKeyExists(snippet, "channelTitle")    ? snippet.channelTitle         : ""),   q.recordCount)>
            <cfset querySetCell(q, "authorurl",         (structKeyExists(snippet, "channelId")       ? snippet.channelId            : ""),   q.recordCount)>
            <cfset querySetCell(q, "averagerating",     0,                                                                                   q.recordCount)>
            <cfset querySetCell(q, "numratings",        0,                                                                                   q.recordCount)>
            <cfset querySetCell(q, "viewcount",         (structKeyExists(stats, "viewCount")         ? stats.viewCount              : "0"),  q.recordCount)>
            <cfset querySetCell(q, "duration",          dur,                                                                                 q.recordCount)>
            <cfset querySetCell(q, "durationFormatted", secondsToHms(dur),                                                                   q.recordCount)>
            <cfset querySetCell(q, "categories",        (structKeyExists(snippet, "categoryId")      ? categoryNameForId(snippet.categoryId) : ""), q.recordCount)>
            <cfset querySetCell(q, "commentsurl",       (structKeyExists(it, "id")                   ? it.id                        : ""),   q.recordCount)>
            <cfset querySetCell(q, "keywords",          keywords,                                                                            q.recordCount)>
            <cfset querySetCell(q, "published",         (structKeyExists(snippet, "publishedAt")     ? snippet.publishedAt          : ""),   q.recordCount)>
            <cfset querySetCell(q, "updated",           (structKeyExists(snippet, "publishedAt")     ? snippet.publishedAt          : ""),   q.recordCount)>
            <cfset querySetCell(q, "description",       (structKeyExists(snippet, "description")     ? snippet.description          : ""),   q.recordCount)>
            <cfset querySetCell(q, "content",           "",                                                                                  q.recordCount)>
            <cfset querySetCell(q, "numcomments",       (structKeyExists(stats, "commentCount")      ? val(stats.commentCount)      : 0),    q.recordCount)>
            <cfset querySetCell(q, "total",             arguments.total,                                                                     q.recordCount)>
        </cfloop>

        <cfreturn q>
    </cffunction>

    <!--- ═══════════════════════════════════════════════════════════════════
          PUBLIC API METHODS
    ═══════════════════════════════════════════════════════════════════════ --->

    <cffunction name="getVideosBySearch" access="public" returntype="query" output="false">
        <cfargument name="search"     type="string"  required="true">
        <cfargument name="sort"       type="string"  required="false" default="relevance">
        <cfargument name="startIndex" type="numeric" required="false" default="1">
        <cfargument name="maxResults" type="numeric" required="false" default="50">
        <cfargument name="lang"       type="string"  required="false" default="">
        <cfargument name="author"     type="string"  required="false" default="">
        <cfargument name="time"       type="string"  required="false" default="">
        <cfargument name="pageToken"  type="string"  required="false" default="">
        <cfargument name="publishedAfter"  type="string"  required="false" default="">
        <cfargument name="publishedBefore" type="string"  required="false" default="">

        <cfset var pairs = [
            { name="part",       value="snippet" },
            { name="type",       value="video" },
            { name="maxResults", value="#min(50, val(arguments.maxResults))#" },
            { name="order",      value=lcase(trim(arguments.sort)) }
        ]>

        <!--- Only append optional params when non-empty --->
        <cfif len(trim(arguments.search))>
            <cfset arrayAppend(pairs, { name="q", value=trim(arguments.search) })>
        </cfif>
        <cfif len(trim(arguments.lang))>
            <cfset arrayAppend(pairs, { name="relevanceLanguage", value=trim(arguments.lang) })>
        </cfif>
        <cfif len(trim(arguments.author))>
            <cfset arrayAppend(pairs, { name="channelId", value=trim(arguments.author) })>
        </cfif>
        <cfif len(trim(arguments.pageToken))>
            <cfset arrayAppend(pairs, { name="pageToken", value=trim(arguments.pageToken) })>
        </cfif>
        <cfset var pa = publishedAfterForTime(arguments.time)>
        <cfset var afterDate = arguments.publishedAfter>
        <cfset var beforeDate = arguments.publishedBefore>
        <cfif isDate(afterDate) AND isDate(beforeDate) AND dateCompare(afterDate, beforeDate) GT 0>
            <cfset afterDate = arguments.publishedBefore>
            <cfset beforeDate = arguments.publishedAfter>
        </cfif>
        <cfif len(trim(afterDate)) AND isDate(afterDate) AND dateCompare(afterDate, now(), "d") GT 0>
            <cfreturn newVideoQuery()>
        </cfif>
        <cfif len(trim(afterDate)) AND isDate(afterDate)>
            <cfset pa = toIsoUtc(afterDate)>
        </cfif>
        <cfif len(pa)>
            <cfset arrayAppend(pairs, { name="publishedAfter", value=pa })>
        </cfif>
        <cfif len(trim(beforeDate)) AND isDate(beforeDate)>
            <cfset arrayAppend(pairs, { name="publishedBefore", value=toIsoUtc(dateAdd("d", 1, beforeDate)) })>
        </cfif>

        <cfset var resp = safeGet("search", pairs)>

        <cfset var ids = []>
        <cfset var i   = 0>
        <cfif structKeyExists(resp, "items")>
            <cfloop from="1" to="#arrayLen(resp.items)#" index="i">
                <cfif structKeyExists(resp.items[i], "id")
                      AND structKeyExists(resp.items[i].id, "videoId")>
                    <cfset arrayAppend(ids, resp.items[i].id.videoId)>
                </cfif>
            </cfloop>
        </cfif>

        <cfif NOT arrayLen(ids)><cfreturn newVideoQuery()></cfif>

        <cfset var total = (structKeyExists(resp, "pageInfo") AND structKeyExists(resp.pageInfo, "totalResults")
                            ? resp.pageInfo.totalResults : arrayLen(ids))>
        <cfset var vresp = videosByIds(arrayToList(ids, ","))>
        <cfreturn buildVideoQueryFromItems(
            items = (structKeyExists(vresp, "items") ? vresp.items : []),
            total = total
        )>
    </cffunction>

    <cffunction name="getChartVideos" access="private" returntype="query" output="false">
        <cfargument name="maxResults" type="numeric" required="false" default="50">
        <cfargument name="regionCode" type="string"  required="false" default="US">
        <cfargument name="categoryId" type="string"  required="false" default="">

        <cfset var pairs = [
            { name="part",       value="snippet,contentDetails,statistics" },
            { name="chart",      value="mostPopular" },
            { name="regionCode", value=arguments.regionCode },
            { name="maxResults", value="#min(50, val(arguments.maxResults))#" }
        ]>
        <cfif len(trim(arguments.categoryId))>
            <cfset arrayAppend(pairs, { name="videoCategoryId", value=trim(arguments.categoryId) })>
        </cfif>

        <cfset var resp = safeGet("videos", pairs)>
        <cfreturn buildVideoQueryFromItems(
            items = (structKeyExists(resp, "items") ? resp.items : []),
            total = (structKeyExists(resp, "pageInfo") AND structKeyExists(resp.pageInfo, "totalResults")
                     ? resp.pageInfo.totalResults : (structKeyExists(resp, "items") ? arrayLen(resp.items) : 0))
        )>
    </cffunction>

    <cffunction name="getMostViewedVideos" access="public" returntype="query" output="false">
        <cfargument name="time"       type="string"  required="false" default="">
        <cfargument name="startIndex" type="numeric" required="false" default="1">
        <cfargument name="maxResults" type="numeric" required="false" default="50">
        <cfreturn getChartVideos(maxResults=arguments.maxResults)>
    </cffunction>

    <cffunction name="getTopRatedVideos" access="public" returntype="query" output="false">
        <cfargument name="time"       type="string"  required="false" default="">
        <cfargument name="startIndex" type="numeric" required="false" default="1">
        <cfargument name="maxResults" type="numeric" required="false" default="50">
        <cfreturn getChartVideos(maxResults=arguments.maxResults)>
    </cffunction>

    <cffunction name="getMostRecentVideos" access="public" returntype="query" output="false">
        <cfargument name="startIndex" type="numeric" required="false" default="1">
        <cfargument name="maxResults" type="numeric" required="false" default="50">
        <cfreturn getVideosBySearch(search="a", sort="date", maxResults=arguments.maxResults)>
    </cffunction>

    <cffunction name="getRecentlyFeaturedVideos" access="public" returntype="query" output="false">
        <cfargument name="startIndex" type="numeric" required="false" default="1">
        <cfargument name="maxResults" type="numeric" required="false" default="50">
        <cfreturn getChartVideos(maxResults=arguments.maxResults)>
    </cffunction>

    <cffunction name="getMostDiscussedVideos" access="public" returntype="query" output="false">
        <cfargument name="time"       type="string"  required="false" default="">
        <cfargument name="startIndex" type="numeric" required="false" default="1">
        <cfargument name="maxResults" type="numeric" required="false" default="50">
        <cfreturn getMostViewedVideos(arguments.time, arguments.startIndex, arguments.maxResults)>
    </cffunction>

    <cffunction name="getMostRespondedVideos" access="public" returntype="query" output="false">
        <cfargument name="time"       type="string"  required="false" default="">
        <cfargument name="startIndex" type="numeric" required="false" default="1">
        <cfargument name="maxResults" type="numeric" required="false" default="50">
        <cfreturn getMostViewedVideos(arguments.time, arguments.startIndex, arguments.maxResults)>
    </cffunction>

    <cffunction name="getMostLinkedVideos" access="public" returntype="query" output="false">
        <cfargument name="time" type="string" required="false" default="">
        <cfreturn getMostViewedVideos(arguments.time, 1, 50)>
    </cffunction>

    <cffunction name="getTopFavoritesVideos" access="public" returntype="query" output="false">
        <cfargument name="time"       type="string"  required="false" default="">
        <cfargument name="startIndex" type="numeric" required="false" default="1">
        <cfargument name="maxResults" type="numeric" required="false" default="50">
        <cfreturn getChartVideos(maxResults=arguments.maxResults)>
    </cffunction>

    <cffunction name="getMobileVideos" access="public" returntype="query" output="false">
        <cfargument name="startIndex" type="numeric" required="false" default="1">
        <cfargument name="maxResults" type="numeric" required="false" default="50">
        <cfreturn getChartVideos(maxResults=arguments.maxResults)>
    </cffunction>

    <cffunction name="getVideosByCategoriesKeywords" access="public" returntype="query" output="false">
        <cfargument name="categories" type="string" required="false" default="">
        <cfargument name="keywords"   type="string" required="false" default="">
        <cfset var q = len(trim(arguments.keywords)) ? trim(arguments.keywords) : trim(arguments.categories)>
        <cfreturn getVideosBySearch(search=(len(q) ? q : "a"), sort="relevance", maxResults=50)>
    </cffunction>

    <cffunction name="getVideo" access="public" returntype="struct" output="false">
        <cfargument name="videoId" type="string" required="true">
        <cfset var resp    = videosByIds(trim(arguments.videoId))>
        <cfset var s       = structNew()>
        <cfset var it      = "">
        <cfset var snippet = "">
        <cfset var stats   = "">
        <cfset var cd      = "">
        <cfset var dur     = 0>

        <cfif NOT (structKeyExists(resp, "items") AND arrayLen(resp.items))><cfreturn s></cfif>

        <cfset it      = resp.items[1]>
        <cfset snippet = it.snippet>
        <cfset stats   = (structKeyExists(it, "statistics")     ? it.statistics     : structNew())>
        <cfset cd      = (structKeyExists(it, "contentDetails") ? it.contentDetails : structNew())>
        <cfset dur     = (structKeyExists(cd, "duration")       ? durationToSeconds(cd.duration) : 0)>

        <cfset s.ID                = it.id>
        <cfset s.title             = snippet.title>
        <cfset s.description       = snippet.description>
        <cfset s.content           = "">
        <cfset s.author            = snippet.channelTitle>
        <cfset s.authorurl         = snippet.channelId>
        <cfset s.categories        = (structKeyExists(snippet, "categoryId") ? categoryNameForId(snippet.categoryId) : "")>
        <cfset s.commentsurl       = it.id>
        <cfset s.duration          = dur>
        <cfset s.durationFormatted = secondsToHms(dur)>
        <cfset s.published         = (structKeyExists(snippet, "publishedAt") ? snippet.publishedAt : "")>
        <cfset s.updated           = s.published>
        <cfset s.viewcount         = (structKeyExists(stats, "viewCount")    ? stats.viewCount    : "0")>
        <cfset s.averagerating     = 0>
        <cfset s.numratings        = 0>
        <cfset s.numcomments       = (structKeyExists(stats, "commentCount") ? val(stats.commentCount) : 0)>
        <cfset s.keywords          = (structKeyExists(snippet, "tags") AND isArray(snippet.tags) ? arrayToList(snippet.tags, ",") : "")>
        <cfreturn s>
    </cffunction>

    <cffunction name="getThumbnail" access="public" returntype="struct" output="false">
        <cfargument name="videoId" type="string" required="true">
        <cfset var resp  = videosByIds(trim(arguments.videoId))>
        <cfset var out   = { thumb2="", thumbwidth=0, thumbheight=0 }>
        <cfset var thumb = "">
        <cfif structKeyExists(resp, "items") AND arrayLen(resp.items)>
            <cfset thumb = bestThumbnail(resp.items[1].snippet.thumbnails)>
            <cfset out.thumb2      = (structKeyExists(thumb, "url")    ? thumb.url        : "")>
            <cfset out.thumbwidth  = (structKeyExists(thumb, "width")  ? val(thumb.width) : 0)>
            <cfset out.thumbheight = (structKeyExists(thumb, "height") ? val(thumb.height): 0)>
        </cfif>
        <cfreturn out>
    </cffunction>

    <cffunction name="getEmbedCode" access="public" returntype="string" output="false">
        <cfargument name="videoId" type="string" required="true">
        <cfset var v = encodeForHtmlAttribute(trim(arguments.videoId))>
        <cfreturn '<iframe width="560" height="315" src="https://www.youtube.com/embed/#v#" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" allowfullscreen></iframe>'>
    </cffunction>

    <cffunction name="getComments" access="public" returntype="query" output="false">
        <cfargument name="commentsurl" type="string" required="true">
        <cfargument name="maxResults" type="numeric" required="false" default="20">
        <cfargument name="pageToken" type="string" required="false" default="">
        <cfreturn getCommentsPage(arguments.commentsurl, arguments.maxResults, arguments.pageToken).comments>
    </cffunction>

    <cffunction name="getCommentsPage" access="public" returntype="struct" output="false">
        <cfargument name="commentsurl" type="string" required="true">
        <cfargument name="maxResults" type="numeric" required="false" default="10">
        <cfargument name="pageToken" type="string" required="false" default="">
        <cfset var videoId = trim(arguments.commentsurl)>
        <cfset var pageSize = int(val(arguments.maxResults))>
        <cfset var token = trim(arguments.pageToken)>
        <cfset var resp = "">
        <cfset var params = []>
        <cfset var q = queryNew("title,content,author,authorurl,published","varchar,varchar,varchar,varchar,varchar")>
        <cfset var i = 0>
        <cfset var snip = "">
        <cfset var authorId = "">
        <cfset var out = { comments = q, nextPageToken = "", total = 0 }>
        <cfif pageSize LT 1><cfset pageSize = 10></cfif>
        <cfif pageSize GT 20><cfset pageSize = 20></cfif>
        <cfif find("/", videoId)><cfset videoId = listLast(videoId, "/")></cfif>
        <cfset params = [
            { name="part",       value="snippet" },
            { name="videoId",    value=videoId },
            { name="maxResults", value=toString(pageSize) },
            { name="textFormat", value="plainText" },
            { name="order",      value="relevance" }
        ]>
        <cfif len(token) AND reFind("^[A-Za-z0-9_\-=+\/]+$", token)>
            <cfset arrayAppend(params, { name="pageToken", value=token })>
        </cfif>
        <cftry>
            <cfset resp = safeGet("commentThreads", params)>
            <cfif structKeyExists(resp, "nextPageToken")>
                <cfset out.nextPageToken = resp.nextPageToken>
            </cfif>
            <cfif structKeyExists(resp, "pageInfo") AND structKeyExists(resp.pageInfo, "totalResults")>
                <cfset out.total = val(resp.pageInfo.totalResults)>
            </cfif>
            <cfif structKeyExists(resp, "items")>
                <cfloop from="1" to="#arrayLen(resp.items)#" index="i">
                    <cfset snip = resp.items[i].snippet.topLevelComment.snippet>
                    <cfset authorId = "">
                    <cfif structKeyExists(snip, "authorChannelId") AND structKeyExists(snip.authorChannelId, "value")>
                        <cfset authorId = snip.authorChannelId.value>
                    </cfif>
                    <cfset queryAddRow(q)>
                    <cfset querySetCell(q, "title", "Comment", q.recordCount)>
                    <cfset querySetCell(q, "content", structKeyExists(snip, "textDisplay") ? snip.textDisplay : "", q.recordCount)>
                    <cfset querySetCell(q, "author", structKeyExists(snip, "authorDisplayName") ? snip.authorDisplayName : "", q.recordCount)>
                    <cfset querySetCell(q, "authorurl", authorId, q.recordCount)>
                    <cfset querySetCell(q, "published", structKeyExists(snip, "publishedAt") ? snip.publishedAt : "", q.recordCount)>
                </cfloop>
            </cfif>
            <cfset out.comments = q>
            <cfcatch>
                <cflog file="videoscript" type="error" text="getCommentsPage: #cfcatch.message#">
            </cfcatch>
        </cftry>
        <cfreturn out>
    </cffunction>

    <cffunction name="getCategories" access="public" returntype="array" output="false">
        <cfargument name="regionCode" type="string" required="false" default="US">
        <cfset var out = arrayNew(1)>
        <cfset var i   = "">
        <cfset ensureCategoryMap(arguments.regionCode)>
        <cfloop collection="#variables.categoryMap#" item="i">
            <cfset arrayAppend(out, variables.categoryMap[i])>
        </cfloop>
        <cfset arraySort(out, "textNoCase")>
        <cfreturn out>
    </cffunction>

    <cffunction name="getVideosByUser" access="public" returntype="query" output="false">
		<cfargument name="username" type="string" required="true">
		<cfset var c        = "">
		<cfset var channelId = "">
		<cfset var uploads  = "">
		<cfset var pl       = "">
		<cfset var ids      = []>
		<cfset var i        = 0>
		<cfset var vresp    = "">
	
		<cftry>
			<cfset c = safeGet("channels", [
				{ name="part",        value="contentDetails,snippet" },
				{ name="forUsername", value=trim(arguments.username) },
				{ name="maxResults",  value="1" }
			])>
			<cfif structKeyExists(c, "items") AND arrayLen(c.items)>
				<cfset channelId = c.items[1].id>
				<cfset uploads   = c.items[1].contentDetails.relatedPlaylists.uploads>
			</cfif>
			<cfcatch></cfcatch>
		</cftry>
	
		<!--- Try uploads playlist --->
		<cfif len(trim(uploads))>
			<cftry>
				<cfset pl = apiGet("playlistItems", [
					{ name="part",       value="snippet" },
					{ name="playlistId", value=uploads },
					{ name="maxResults", value="50" }
				])>
				<cfif structKeyExists(pl, "items")>
					<cfloop from="1" to="#arrayLen(pl.items)#" index="i">
						<cfif structKeyExists(pl.items[i], "snippet")
							  AND structKeyExists(pl.items[i].snippet, "resourceId")
							  AND structKeyExists(pl.items[i].snippet.resourceId, "videoId")>
							<cfset arrayAppend(ids, pl.items[i].snippet.resourceId.videoId)>
						</cfif>
					</cfloop>
				</cfif>
				<cfcatch>
					<!--- Playlist 404 — fall through to channelId search --->
					<cfset logEntry("WARN", "playlistItems 404 for #uploads#, falling back to channelId search")>
				</cfcatch>
			</cftry>
		</cfif>
	
		<!--- Got IDs from playlist — fetch full video details --->
		<cfif arrayLen(ids)>
			<cfset vresp = videosByIds(arrayToList(ids, ","))>
			<cfreturn buildVideoQueryFromItems(
				items = (structKeyExists(vresp, "items") ? vresp.items : []),
				total = arrayLen(ids)
			)>
		</cfif>
	
		<!--- Fallback 1: search by channelId if we have it --->
		<cfif len(trim(channelId))>
			<cfreturn getVideosBySearch(search="", sort="date", maxResults=50, author=channelId)>
		</cfif>
	
		<!--- Fallback 2: search by username string --->
		<cfreturn getVideosBySearch(search=trim(arguments.username), sort="date", maxResults=50)>
	</cffunction>
	

    <cffunction name="getPlaylists" access="public" returntype="query" output="false">
        <cfargument name="username" type="string" required="true">
        <cfset var q    = queryNew("url,title,playlistId","varchar,varchar,varchar")>
        <cfset var resp = "">
        <cfset var i    = 0>
        <cftry>
            <cfset resp = safeGet("playlists", [
                { name="part",       value="snippet" },
                { name="channelId",  value=trim(arguments.username) },
                { name="maxResults", value="25" }
            ])>
            <cfif structKeyExists(resp, "items")>
                <cfloop from="1" to="#arrayLen(resp.items)#" index="i">
                    <cfset queryAddRow(q)>
                    <cfset querySetCell(q, "playlistId", resp.items[i].id,            q.recordCount)>
                    <cfset querySetCell(q, "title",      resp.items[i].snippet.title, q.recordCount)>
                    <cfset querySetCell(q, "url",        resp.items[i].id,            q.recordCount)>
                </cfloop>
            </cfif>
            <cfcatch></cfcatch>
        </cftry>
        <cfreturn q>
    </cffunction>

    <cffunction name="getPlaylistTitle" access="public" returntype="string" output="false">
        <cfargument name="playlistId" type="string" required="true">
        <cfset var resp = "">
        <cfset var pid = trim(arguments.playlistId)>
        <cfif NOT len(pid)><cfreturn ""></cfif>
        <cftry>
            <cfset resp = safeGet("playlists", [
                { name="part", value="snippet" },
                { name="id",   value=pid }
            ])>
            <cfif structKeyExists(resp, "items") AND isArray(resp.items) AND arrayLen(resp.items) GT 0 AND structKeyExists(resp.items[1].snippet, "title")>
                <cfreturn resp.items[1].snippet.title>
            </cfif>
            <cfcatch></cfcatch>
        </cftry>
        <cfreturn "">
    </cffunction>

    <cffunction name="getVideosByPlaylistId" access="public" returntype="query" output="false">
        <cfargument name="playlistId" type="string" required="true">
        <cfargument name="maxResults" type="numeric" required="false" default="50">
        <cfset var ids = []>
        <cfset var pl = "">
        <cfset var i = 0>
        <cfset var vresp = "">
        <cfset var pid = trim(arguments.playlistId)>
        <cfif NOT len(pid)><cfreturn newVideoQuery()></cfif>
        <cftry>
            <cfset pl = safeGet("playlistItems", [
                { name="part",       value="snippet" },
                { name="playlistId", value=pid },
                { name="maxResults", value="#min(50, max(1, arguments.maxResults))#" }
            ])>
            <cfif structKeyExists(pl, "items")>
                <cfloop from="1" to="#arrayLen(pl.items)#" index="i">
                    <cfif structKeyExists(pl.items[i], "snippet") AND structKeyExists(pl.items[i].snippet, "resourceId") AND structKeyExists(pl.items[i].snippet.resourceId, "videoId")>
                        <cfset arrayAppend(ids, pl.items[i].snippet.resourceId.videoId)>
                    </cfif>
                </cfloop>
            </cfif>
            <cfif arrayLen(ids)>
                <cfset vresp = videosByIds(arrayToList(ids, ","))>
                <cfreturn buildVideoQueryFromItems(
                    items = (structKeyExists(vresp, "items") ? vresp.items : []),
                    total = (structKeyExists(pl, "pageInfo") AND structKeyExists(pl.pageInfo, "totalResults") ? pl.pageInfo.totalResults : arrayLen(ids))
                )>
            </cfif>
            <cfcatch></cfcatch>
        </cftry>
        <cfreturn newVideoQuery()>
    </cffunction>

    <cffunction name="getMonthDayVideos" access="public" returntype="struct" output="false" hint="Newest videos published on each day of a month, grouped for the calendar.">
        <cfargument name="year" type="numeric" required="true">
        <cfargument name="month" type="numeric" required="true">
        <cfset var out = { "ok" = true, "year" = int(arguments.year), "month" = int(arguments.month), "days" = [] }>
        <cfset var dayCount = daysInMonth(createDate(out.year, out.month, 1))>
        <cfset var d = 0>
        <cfset var stamp = "">
        <cfset var q = "">
        <cfset var todayStamp = dateFormat(now(), "yyyy-mm-dd")>
        <cfloop from="1" to="#dayCount#" index="d">
            <cfset stamp = dateFormat(createDate(out.year, out.month, d), "yyyy-mm-dd")>
            <cfif stamp GT todayStamp>
                <cfset arrayAppend(out.days, { "date" = stamp, "count" = 0, "capped" = false, "categories" = [], "videos" = [] })>
            <cfelse>
                <cfset q = getVideosBySearch(search="", sort="date", maxResults=50, publishedAfter=stamp, publishedBefore=stamp)>
                <cfset arrayAppend(out.days, summarizeDayVideos(stamp, q))>
            </cfif>
        </cfloop>
        <cfreturn out>
    </cffunction>

    <cffunction name="summarizeDayVideos" access="private" returntype="struct" output="false">
        <cfargument name="stamp" type="string" required="true">
        <cfargument name="q" type="query" required="true">
        <cfset var day = { "date" = arguments.stamp, "count" = 0, "capped" = false, "categories" = [], "videos" = [] }>
        <cfset var cats = structNew()>
        <cfset var catName = "">
        <cfset var names = "">
        <cfset var i = 0>
        <cfset var catRows = []>
        <cfloop query="arguments.q">
            <cfset catName = len(trim(categories)) ? trim(categories) : "Uncategorized">
            <cfif NOT structKeyExists(cats, catName)><cfset cats[catName] = 0></cfif>
            <cfset cats[catName] = cats[catName] + 1>
            <cfset arrayAppend(day.videos, {
                "id" = ID,
                "title" = title,
                "category" = catName,
                "author" = author
            })>
        </cfloop>
        <cfset day.count = arguments.q.recordCount>
        <cfset day.capped = arguments.q.recordCount GTE 50>
        <cfset names = structKeyArray(cats)>
        <cfloop from="1" to="#arrayLen(names)#" index="i">
            <cfset arrayAppend(catRows, { "name" = names[i], "count" = cats[names[i]] })>
        </cfloop>
        <cfset arraySort(catRows, function(a, b) {
            if (a.count EQ b.count) return compareNoCase(a.name, b.name);
            return b.count - a.count;
        })>
        <cfset day.categories = catRows>
        <cfreturn day>
    </cffunction>

    <cffunction name="getProfile" access="public" returntype="struct" output="false">
        <cfargument name="username" type="string" required="true">
        <cfset var resp = structNew()>
        <cftry>
            <cfset resp = safeGet("channels", [
                { name="part",        value="snippet,statistics" },
                { name="forUsername", value=trim(arguments.username) },
                { name="maxResults",  value="1" }
            ])>
            <cfcatch></cfcatch>
        </cftry>
        <cfreturn resp>
    </cffunction>

</cfcomponent>
