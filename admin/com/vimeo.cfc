<cfcomponent output="false" hint="Vimeo API client. Returns the same query columns as YouTube.">

	<cfset variables.dsn = "">
	<cfset variables.dbUser = "">
	<cfset variables.dbPass = "">
	<cfset variables.token = "">

	<cffunction name="init" access="public" returntype="any" output="false">
		<cfargument name="dsn" type="string" required="false" default="">
		<cfargument name="dbUser" type="string" required="false" default="">
		<cfargument name="dbPass" type="string" required="false" default="">
		<cfargument name="token" type="string" required="false" default="">
		<cfset variables.dsn = arguments.dsn>
		<cfset variables.dbUser = arguments.dbUser>
		<cfset variables.dbPass = arguments.dbPass>
		<cfset variables.token = trim(arguments.token)>
		<cfreturn this>
	</cffunction>

	<cffunction name="newVideoQuery" access="private" returntype="query" output="false">
		<cfreturn queryNew(
			"ID,title,thumbnail_url,thumbnail_width,thumbnail_height,author,authorurl,averagerating,numratings,viewcount,duration,durationFormatted,categories,commentsurl,keywords,published,updated,description,content,numcomments,total",
			"varchar,varchar,varchar,integer,integer,varchar,varchar,decimal,integer,varchar,integer,varchar,varchar,varchar,varchar,varchar,varchar,varchar,varchar,integer,integer"
		)>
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

	<cffunction name="nativeId" access="private" returntype="string" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfset var s = trim(arguments.videoId)>
		<cfif left(lcase(s), 6) EQ "vimeo:"><cfset s = mid(s, 7, len(s))></cfif>
		<cfif find("/", s)><cfset s = listLast(s, "/")></cfif>
		<cfreturn reReplace(s, "[^0-9]", "", "all")>
	</cffunction>

	<cffunction name="apiGet" access="private" returntype="struct" output="false">
		<cfargument name="path" type="string" required="true">
		<cfset var httpRes = "">
		<cfset var token = variables.token>
		<cfif NOT len(token) AND structKeyExists(application, "videoSettings")>
			<cfset token = application.videoSettings.vimeoAPI>
		</cfif>
		<cfif NOT len(token)>
			<cfreturn { ok=false, data={} }>
		</cfif>
		<cftry>
			<cfhttp url="https://api.vimeo.com#arguments.path#" method="get" result="httpRes" timeout="20" charset="utf-8">
				<cfhttpparam type="header" name="Authorization" value="Bearer #token#">
				<cfhttpparam type="header" name="Accept" value="application/vnd.vimeo.*+json;version=3.4">
			</cfhttp>
			<cfif left(httpRes.statusCode, 3) EQ "200" AND isJSON(httpRes.fileContent)>
				<cfreturn { ok=true, data=deserializeJSON(httpRes.fileContent) }>
			</cfif>
			<cfcatch></cfcatch>
		</cftry>
		<cfreturn { ok=false, data={} }>
	</cffunction>

	<cffunction name="thumbFrom" access="private" returntype="string" output="false">
		<cfargument name="item" type="struct" required="true">
		<cfset var i = 0>
		<cfif structKeyExists(arguments.item, "pictures") AND structKeyExists(arguments.item.pictures, "sizes") AND isArray(arguments.item.pictures.sizes) AND arrayLen(arguments.item.pictures.sizes)>
			<cfset i = arrayLen(arguments.item.pictures.sizes)>
			<cfif structKeyExists(arguments.item.pictures.sizes[i], "link")>
				<cfreturn arguments.item.pictures.sizes[i].link>
			</cfif>
		</cfif>
		<cfreturn "">
	</cffunction>

	<cffunction name="appendItem" access="private" returntype="void" output="false">
		<cfargument name="q" type="query" required="true">
		<cfargument name="item" type="struct" required="true">
		<cfargument name="total" type="numeric" required="false" default="0">
		<cfset var id = "">
		<cfset var dur = 0>
		<cfif structKeyExists(arguments.item, "uri")><cfset id = listLast(arguments.item.uri, "/")></cfif>
		<cfif NOT len(id)><cfreturn></cfif>
		<cfif structKeyExists(arguments.item, "duration")><cfset dur = val(arguments.item.duration)></cfif>
		<cfset queryAddRow(arguments.q)>
		<cfset querySetCell(arguments.q, "ID", id, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "title", structKeyExists(arguments.item, "name") ? arguments.item.name : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "thumbnail_url", thumbFrom(arguments.item), arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "thumbnail_width", 320, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "thumbnail_height", 180, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "author", (structKeyExists(arguments.item, "user") AND structKeyExists(arguments.item.user, "name")) ? arguments.item.user.name : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "authorurl", (structKeyExists(arguments.item, "user") AND structKeyExists(arguments.item.user, "uri")) ? listLast(arguments.item.user.uri, "/") : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "averagerating", 0, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "numratings", 0, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "viewcount", (structKeyExists(arguments.item, "stats") AND structKeyExists(arguments.item.stats, "plays")) ? val(arguments.item.stats.plays) : 0, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "duration", dur, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "durationFormatted", secondsToHms(dur), arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "categories", "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "commentsurl", id, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "keywords", "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "published", structKeyExists(arguments.item, "created_time") ? arguments.item.created_time : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "updated", structKeyExists(arguments.item, "modified_time") ? arguments.item.modified_time : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "description", structKeyExists(arguments.item, "description") ? arguments.item.description : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "content", "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "numcomments", (structKeyExists(arguments.item, "metadata") AND structKeyExists(arguments.item.metadata, "connections") AND structKeyExists(arguments.item.metadata.connections, "comments") AND structKeyExists(arguments.item.metadata.connections.comments, "total")) ? val(arguments.item.metadata.connections.comments.total) : 0, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "total", arguments.total, arguments.q.recordCount)>
	</cffunction>

	<cffunction name="queryFromData" access="private" returntype="query" output="false">
		<cfargument name="data" type="struct" required="true">
		<cfset var q = newVideoQuery()>
		<cfset var i = 0>
		<cfset var total = 0>
		<cfif structKeyExists(arguments.data, "total")><cfset total = val(arguments.data.total)></cfif>
		<cfif structKeyExists(arguments.data, "data") AND isArray(arguments.data.data)>
			<cfif total EQ 0><cfset total = arrayLen(arguments.data.data)></cfif>
			<cfloop from="1" to="#arrayLen(arguments.data.data)#" index="i">
				<cfset appendItem(q, arguments.data.data[i], total)>
			</cfloop>
		</cfif>
		<cfreturn q>
	</cffunction>

	<cffunction name="getVideosBySearch" access="public" returntype="query" output="false">
		<cfargument name="search" type="string" required="true">
		<cfargument name="sort" type="string" required="false" default="relevance">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfargument name="lang" type="string" required="false" default="">
		<cfargument name="author" type="string" required="false" default="">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="publishedAfter" type="string" required="false" default="">
		<cfargument name="publishedBefore" type="string" required="false" default="">
		<cfset var sortVal = "relevant">
		<cfset var path = "">
		<cfset var resp = "">
		<cfif lcase(arguments.sort) EQ "date" OR lcase(arguments.sort) EQ "published"><cfset sortVal = "date"></cfif>
		<cfif lcase(arguments.sort) EQ "viewcount"><cfset sortVal = "plays"></cfif>
		<cfset path = "/videos?per_page=#min(50, max(1, val(arguments.maxResults)))#&query=#encodeForUrl(trim(arguments.search))#&sort=#encodeForUrl(sortVal)#">
		<cfset resp = apiGet(path)>
		<cfif NOT resp.ok><cfreturn newVideoQuery()></cfif>
		<cfreturn queryFromData(resp.data)>
	</cffunction>

	<cffunction name="chartSearch" access="private" returntype="query" output="false">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn getVideosBySearch(search="a", sort="plays", maxResults=arguments.maxResults)>
	</cffunction>

	<cffunction name="getMostViewedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn chartSearch(arguments.maxResults)>
	</cffunction>
	<cffunction name="getTopRatedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn chartSearch(arguments.maxResults)>
	</cffunction>
	<cffunction name="getMostRecentVideos" access="public" returntype="query" output="false">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn getVideosBySearch(search="a", sort="date", maxResults=arguments.maxResults)>
	</cffunction>
	<cffunction name="getRecentlyFeaturedVideos" access="public" returntype="query" output="false">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn chartSearch(arguments.maxResults)>
	</cffunction>
	<cffunction name="getMostDiscussedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn chartSearch(arguments.maxResults)>
	</cffunction>
	<cffunction name="getMostRespondedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn chartSearch(arguments.maxResults)>
	</cffunction>
	<cffunction name="getMostLinkedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfreturn chartSearch(50)>
	</cffunction>
	<cffunction name="getTopFavoritesVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn chartSearch(arguments.maxResults)>
	</cffunction>
	<cffunction name="getMobileVideos" access="public" returntype="query" output="false">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn chartSearch(arguments.maxResults)>
	</cffunction>
	<cffunction name="getVideosByCategoriesKeywords" access="public" returntype="query" output="false">
		<cfargument name="categories" type="string" required="false" default="">
		<cfargument name="keywords" type="string" required="false" default="">
		<cfset var q = len(trim(arguments.keywords)) ? trim(arguments.keywords) : trim(arguments.categories)>
		<cfreturn getVideosBySearch(search=(len(q) ? q : "a"), sort="relevance", maxResults=50)>
	</cffunction>

	<cffunction name="getVideo" access="public" returntype="struct" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfset var id = nativeId(arguments.videoId)>
		<cfset var resp = "">
		<cfset var q = "">
		<cfset var s = structNew()>
		<cfif NOT len(id)><cfreturn s></cfif>
		<cfset resp = apiGet("/videos/#id#")>
		<cfif NOT resp.ok><cfreturn s></cfif>
		<cfset q = newVideoQuery()>
		<cfset appendItem(q, resp.data, 1)>
		<cfif NOT q.recordCount><cfreturn s></cfif>
		<cfset s.ID = q.ID>
		<cfset s.title = q.title>
		<cfset s.description = q.description>
		<cfset s.content = "">
		<cfset s.author = q.author>
		<cfset s.authorurl = q.authorurl>
		<cfset s.categories = q.categories>
		<cfset s.commentsurl = q.commentsurl>
		<cfset s.duration = q.durationFormatted>
		<cfset s.durationFormatted = q.durationFormatted>
		<cfset s.published = q.published>
		<cfset s.updated = q.updated>
		<cfset s.viewcount = q.viewcount>
		<cfset s.averagerating = 0>
		<cfset s.numratings = 0>
		<cfset s.numcomments = q.numcomments>
		<cfset s.keywords = q.keywords>
		<cfreturn s>
	</cffunction>

	<cffunction name="getThumbnail" access="public" returntype="struct" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfset var v = getVideo(arguments.videoId)>
		<cfset var out = { thumb2="", thumbwidth=0, thumbheight=0 }>
		<cfif structKeyExists(v, "ID")>
			<cfset var resp = apiGet("/videos/#nativeId(arguments.videoId)#")>
			<cfif resp.ok><cfset out.thumb2 = thumbFrom(resp.data)></cfif>
		</cfif>
		<cfreturn out>
	</cffunction>

	<cffunction name="getEmbedCode" access="public" returntype="string" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfset var v = encodeForHtmlAttribute(nativeId(arguments.videoId))>
		<cfreturn '<iframe src="https://player.vimeo.com/video/#v#" width="560" height="315" frameborder="0" allow="autoplay; fullscreen; picture-in-picture" allowfullscreen title="Vimeo video player"></iframe>'>
	</cffunction>

	<cffunction name="getComments" access="public" returntype="query" output="false">
		<cfargument name="commentsurl" type="string" required="true">
		<cfargument name="maxResults" type="numeric" required="false" default="20">
		<cfargument name="pageToken" type="string" required="false" default="">
		<cfreturn queryNew("title,content,author,authorurl,published","varchar,varchar,varchar,varchar,varchar")>
	</cffunction>
	<cffunction name="getCommentsPage" access="public" returntype="struct" output="false">
		<cfargument name="commentsurl" type="string" required="true">
		<cfargument name="maxResults" type="numeric" required="false" default="10">
		<cfargument name="pageToken" type="string" required="false" default="">
		<cfreturn { comments = queryNew("title,content,author,authorurl,published","varchar,varchar,varchar,varchar,varchar"), nextPageToken = "", total = 0 }>
	</cffunction>

	<cffunction name="getCategories" access="public" returntype="array" output="false">
		<cfreturn ["Animation","Comedy","Documentary","Music","Sports","Travel"]>
	</cffunction>

	<cffunction name="getVideosByUser" access="public" returntype="query" output="false">
		<cfargument name="username" type="string" required="true">
		<cfreturn getVideosBySearch(search=trim(arguments.username), sort="date", maxResults=50)>
	</cffunction>
	<cffunction name="getPlaylists" access="public" returntype="query" output="false">
		<cfargument name="username" type="string" required="true">
		<cfreturn queryNew("url,title,playlistId","varchar,varchar,varchar")>
	</cffunction>
	<cffunction name="getPlaylistTitle" access="public" returntype="string" output="false">
		<cfargument name="playlistId" type="string" required="true">
		<cfreturn "">
	</cffunction>
	<cffunction name="getVideosByPlaylistId" access="public" returntype="query" output="false">
		<cfargument name="playlistId" type="string" required="true">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn newVideoQuery()>
	</cffunction>
	<cffunction name="getProfile" access="public" returntype="struct" output="false">
		<cfargument name="username" type="string" required="true">
		<cfreturn structNew()>
	</cffunction>
	<cffunction name="getMonthDayVideos" access="public" returntype="struct" output="false">
		<cfargument name="year" type="numeric" required="true">
		<cfargument name="month" type="numeric" required="true">
		<cfreturn { "ok" = true, "year" = int(arguments.year), "month" = int(arguments.month), "days" = [] }>
	</cffunction>
	<cffunction name="getQuotaStatus" access="public" returntype="struct" output="false">
		<cfreturn { quota=0, used=0, remaining=0, percent=0, isExceeded=false, isWarning=false, isDanger=false, resetDate="", color="success", label="OK" }>
	</cffunction>
	<cffunction name="getApiKey" access="public" returntype="string" output="false">
		<cfreturn variables.token>
	</cffunction>

</cfcomponent>
