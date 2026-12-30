<cfcomponent output="false" hint="Dailymotion API client. Returns the same query columns as YouTube.">

	<cfset variables.apiKey = "">

	<cffunction name="init" access="public" returntype="any" output="false">
		<cfargument name="dsn" type="string" required="false" default="">
		<cfargument name="dbUser" type="string" required="false" default="">
		<cfargument name="dbPass" type="string" required="false" default="">
		<cfargument name="apiKey" type="string" required="false" default="">
		<cfset variables.apiKey = trim(arguments.apiKey)>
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
		<cfif left(lcase(s), 12) EQ "dailymotion:"><cfset s = mid(s, 13, len(s))></cfif>
		<cfreturn reReplace(s, "[^A-Za-z0-9]", "", "all")>
	</cffunction>

	<cffunction name="fields" access="private" returntype="string" output="false">
		<cfreturn "id,title,thumbnail_url,owner.screenname,owner.id,views_total,duration,created_time,description,tags,comments_total,channel">
	</cffunction>

	<cffunction name="apiGet" access="private" returntype="struct" output="false">
		<cfargument name="path" type="string" required="true">
		<cfset var httpRes = "">
		<cfset var url = "https://api.dailymotion.com#arguments.path#">
		<cfset var key = variables.apiKey>
		<cfif NOT len(key) AND structKeyExists(application, "videoSettings")>
			<cfset key = application.videoSettings.dailymotionAPI>
		</cfif>
		<cfif len(key)>
			<cfset url &= (find("?", url) ? "&" : "?") & "api_key=" & encodeForUrl(key)>
		</cfif>
		<cftry>
			<cfhttp url="#url#" method="get" result="httpRes" timeout="20" charset="utf-8">
			<cfif left(httpRes.statusCode, 3) EQ "200" AND isJSON(httpRes.fileContent)>
				<cfreturn { ok=true, data=deserializeJSON(httpRes.fileContent) }>
			</cfif>
			<cfcatch></cfcatch>
		</cftry>
		<cfreturn { ok=false, data={} }>
	</cffunction>

	<cffunction name="appendItem" access="private" returntype="void" output="false">
		<cfargument name="q" type="query" required="true">
		<cfargument name="item" type="struct" required="true">
		<cfargument name="total" type="numeric" required="false" default="0">
		<cfset var dur = structKeyExists(arguments.item, "duration") ? val(arguments.item.duration) : 0>
		<cfset var published = "">
		<cfif NOT structKeyExists(arguments.item, "id")><cfreturn></cfif>
		<cfif structKeyExists(arguments.item, "created_time") AND isNumeric(arguments.item.created_time)>
			<cfset published = dateTimeFormat(dateAdd("s", val(arguments.item.created_time), dateConvert("utc2Local", createDateTime(1970,1,1,0,0,0))), "yyyy-mm-dd HH:nn:ss")>
		</cfif>
		<cfset queryAddRow(arguments.q)>
		<cfset querySetCell(arguments.q, "ID", arguments.item.id, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "title", structKeyExists(arguments.item, "title") ? arguments.item.title : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "thumbnail_url", structKeyExists(arguments.item, "thumbnail_url") ? arguments.item.thumbnail_url : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "thumbnail_width", 320, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "thumbnail_height", 180, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "author", structKeyExists(arguments.item, "owner.screenname") ? arguments.item["owner.screenname"] : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "authorurl", structKeyExists(arguments.item, "owner.id") ? arguments.item["owner.id"] : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "averagerating", 0, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "numratings", 0, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "viewcount", structKeyExists(arguments.item, "views_total") ? val(arguments.item.views_total) : 0, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "duration", dur, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "durationFormatted", secondsToHms(dur), arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "categories", structKeyExists(arguments.item, "channel") ? arguments.item.channel : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "commentsurl", arguments.item.id, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "keywords", (structKeyExists(arguments.item, "tags") AND isArray(arguments.item.tags)) ? arrayToList(arguments.item.tags, ",") : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "published", published, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "updated", published, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "description", structKeyExists(arguments.item, "description") ? arguments.item.description : "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "content", "", arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "numcomments", structKeyExists(arguments.item, "comments_total") ? val(arguments.item.comments_total) : 0, arguments.q.recordCount)>
		<cfset querySetCell(arguments.q, "total", arguments.total, arguments.q.recordCount)>
	</cffunction>

	<cffunction name="queryFromList" access="private" returntype="query" output="false">
		<cfargument name="data" type="struct" required="true">
		<cfset var q = newVideoQuery()>
		<cfset var i = 0>
		<cfset var total = 0>
		<cfif structKeyExists(arguments.data, "total")><cfset total = val(arguments.data.total)></cfif>
		<cfif structKeyExists(arguments.data, "list") AND isArray(arguments.data.list)>
			<cfif total EQ 0><cfset total = arrayLen(arguments.data.list)></cfif>
			<cfloop from="1" to="#arrayLen(arguments.data.list)#" index="i">
				<cfset appendItem(q, arguments.data.list[i], total)>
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
		<cfset var sortVal = "relevance">
		<cfset var path = "">
		<cfset var resp = "">
		<cfif lcase(arguments.sort) EQ "date" OR lcase(arguments.sort) EQ "published"><cfset sortVal = "recent"></cfif>
		<cfif lcase(arguments.sort) EQ "viewcount"><cfset sortVal = "visited"></cfif>
		<cfif lcase(arguments.sort) EQ "rating"><cfset sortVal = "rated"></cfif>
		<cfset path = "/videos?fields=#encodeForUrl(fields())#&limit=#min(50, max(1, val(arguments.maxResults)))#&search=#encodeForUrl(trim(arguments.search))#&sort=#encodeForUrl(sortVal)#">
		<cfif len(trim(arguments.publishedAfter)) AND isDate(arguments.publishedAfter)>
			<cfset path &= "&created_after=" & dateDiff("s", createDateTime(1970,1,1,0,0,0), arguments.publishedAfter)>
		</cfif>
		<cfif len(trim(arguments.publishedBefore)) AND isDate(arguments.publishedBefore)>
			<cfset path &= "&created_before=" & dateDiff("s", createDateTime(1970,1,1,0,0,0), arguments.publishedBefore)>
		</cfif>
		<cfset resp = apiGet(path)>
		<cfif NOT resp.ok><cfreturn newVideoQuery()></cfif>
		<cfreturn queryFromList(resp.data)>
	</cffunction>

	<cffunction name="listSorted" access="private" returntype="query" output="false">
		<cfargument name="sort" type="string" required="false" default="trending">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfset var resp = apiGet("/videos?fields=#encodeForUrl(fields())#&limit=#min(50, max(1, val(arguments.maxResults)))#&sort=#encodeForUrl(arguments.sort)#")>
		<cfif NOT resp.ok><cfreturn newVideoQuery()></cfif>
		<cfreturn queryFromList(resp.data)>
	</cffunction>

	<cffunction name="getMostViewedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn listSorted("visited", arguments.maxResults)>
	</cffunction>
	<cffunction name="getTopRatedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn listSorted("rated", arguments.maxResults)>
	</cffunction>
	<cffunction name="getMostRecentVideos" access="public" returntype="query" output="false">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn listSorted("recent", arguments.maxResults)>
	</cffunction>
	<cffunction name="getRecentlyFeaturedVideos" access="public" returntype="query" output="false">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn listSorted("trending", arguments.maxResults)>
	</cffunction>
	<cffunction name="getMostDiscussedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn listSorted("commented", arguments.maxResults)>
	</cffunction>
	<cffunction name="getMostRespondedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn listSorted("commented", arguments.maxResults)>
	</cffunction>
	<cffunction name="getMostLinkedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfreturn listSorted("trending", 50)>
	</cffunction>
	<cffunction name="getTopFavoritesVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn listSorted("trending", arguments.maxResults)>
	</cffunction>
	<cffunction name="getMobileVideos" access="public" returntype="query" output="false">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn listSorted("trending", arguments.maxResults)>
	</cffunction>
	<cffunction name="getVideosByCategoriesKeywords" access="public" returntype="query" output="false">
		<cfargument name="categories" type="string" required="false" default="">
		<cfargument name="keywords" type="string" required="false" default="">
		<cfset var q = len(trim(arguments.keywords)) ? trim(arguments.keywords) : trim(arguments.categories)>
		<cfreturn getVideosBySearch(search=(len(q) ? q : "news"), sort="relevance", maxResults=50)>
	</cffunction>

	<cffunction name="getVideo" access="public" returntype="struct" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfset var id = nativeId(arguments.videoId)>
		<cfset var resp = "">
		<cfset var q = newVideoQuery()>
		<cfset var s = structNew()>
		<cfif NOT len(id)><cfreturn s></cfif>
		<cfset resp = apiGet("/video/#id#?fields=#encodeForUrl(fields())#")>
		<cfif NOT resp.ok><cfreturn s></cfif>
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
		<cfset var out = { thumb2="", thumbwidth=320, thumbheight=180 }>
		<cfif structKeyExists(v, "ID")>
			<cfset var resp = apiGet("/video/#nativeId(arguments.videoId)#?fields=thumbnail_url")>
			<cfif resp.ok AND structKeyExists(resp.data, "thumbnail_url")><cfset out.thumb2 = resp.data.thumbnail_url></cfif>
		</cfif>
		<cfreturn out>
	</cffunction>

	<cffunction name="getEmbedCode" access="public" returntype="string" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfset var v = encodeForHtmlAttribute(nativeId(arguments.videoId))>
		<cfreturn '<iframe src="https://www.dailymotion.com/embed/video/#v#" width="560" height="315" frameborder="0" allowfullscreen title="Dailymotion video player"></iframe>'>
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
		<cfreturn ["news","sport","music","tech","fun","tv"]>
	</cffunction>
	<cffunction name="getVideosByUser" access="public" returntype="query" output="false">
		<cfargument name="username" type="string" required="true">
		<cfset var resp = apiGet("/user/#encodeForUrl(trim(arguments.username))#/videos?fields=#encodeForUrl(fields())#&limit=50")>
		<cfif NOT resp.ok><cfreturn getVideosBySearch(search=trim(arguments.username), sort="date")></cfif>
		<cfreturn queryFromList(resp.data)>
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
		<cfreturn variables.apiKey>
	</cffunction>

</cfcomponent>
