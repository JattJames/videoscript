<cfcomponent output="false" hint="Facade over the single active video provider.">

	<cfset variables.dsn = "">
	<cfset variables.dbUser = "">
	<cfset variables.dbPass = "">
	<cfset variables.youtube = "">
	<cfset variables.vimeo = "">
	<cfset variables.dailymotion = "">
	<cfset variables.api = "">

	<cffunction name="init" access="public" returntype="any" output="false">
		<cfargument name="dsn" type="string" required="false" default="">
		<cfargument name="dbUser" type="string" required="false" default="">
		<cfargument name="dbPass" type="string" required="false" default="">
		<cfset variables.dsn = arguments.dsn>
		<cfset variables.dbUser = arguments.dbUser>
		<cfset variables.dbPass = arguments.dbPass>
		<cfset variables.api = createObject("component", "admin.com.VideoApi").init(dsn=arguments.dsn, dbUser=arguments.dbUser, dbPass=arguments.dbPass)>
		<cfset variables.youtube = createObject("component", "admin.com.yourtube").init(dsn=arguments.dsn, dbUser=arguments.dbUser, dbPass=arguments.dbPass)>
		<cfreturn this>
	</cffunction>

	<cffunction name="settings" access="public" returntype="struct" output="false">
		<cfif structKeyExists(application, "videoSettings") AND isStruct(application.videoSettings)>
			<cfreturn application.videoSettings>
		</cfif>
		<cfset application.videoSettings = variables.api.getSettings()>
		<cfreturn application.videoSettings>
	</cffunction>

	<cffunction name="source" access="public" returntype="string" output="false">
		<cfreturn settings().source>
	</cffunction>

	<cffunction name="getClient" access="private" returntype="any" output="false">
		<cfset var s = settings()>
		<cfif s.source EQ "vimeo">
			<cfif NOT isObject(variables.vimeo)>
				<cfset variables.vimeo = createObject("component", "admin.com.vimeo").init(dsn=variables.dsn, dbUser=variables.dbUser, dbPass=variables.dbPass, token=s.vimeoAPI)>
			</cfif>
			<cfreturn variables.vimeo>
		</cfif>
		<cfif s.source EQ "dailymotion">
			<cfif NOT isObject(variables.dailymotion)>
				<cfset variables.dailymotion = createObject("component", "admin.com.dailymotion").init(dsn=variables.dsn, dbUser=variables.dbUser, dbPass=variables.dbPass, apiKey=s.dailymotionAPI)>
			</cfif>
			<cfreturn variables.dailymotion>
		</cfif>
		<cfreturn variables.youtube>
	</cffunction>

	<cffunction name="prefixFor" access="private" returntype="string" output="false">
		<cfset var src = source()>
		<cfif src EQ "vimeo"><cfreturn "vimeo:"></cfif>
		<cfif src EQ "dailymotion"><cfreturn "dailymotion:"></cfif>
		<cfreturn "">
	</cffunction>

	<cffunction name="nativeId" access="public" returntype="string" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfset var s = trim(arguments.videoId)>
		<cfif left(lcase(s), 6) EQ "vimeo:"><cfreturn mid(s, 7, len(s))></cfif>
		<cfif left(lcase(s), 12) EQ "dailymotion:"><cfreturn mid(s, 13, len(s))></cfif>
		<cfreturn s>
	</cffunction>

	<cffunction name="publicId" access="public" returntype="string" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfset var native = nativeId(arguments.videoId)>
		<cfset var p = prefixFor()>
		<cfif len(p) AND left(lcase(trim(arguments.videoId)), len(p)) EQ p>
			<cfreturn trim(arguments.videoId)>
		</cfif>
		<cfreturn p & native>
	</cffunction>

	<cffunction name="prefixQuery" access="private" returntype="query" output="false">
		<cfargument name="q" type="query" required="true">
		<cfset var i = 0>
		<cfif source() EQ "youtube"><cfreturn arguments.q></cfif>
		<cfloop from="1" to="#arguments.q.recordCount#" index="i">
			<cfif len(trim(arguments.q.ID[i]))>
				<cfset querySetCell(arguments.q, "ID", publicId(arguments.q.ID[i]), i)>
			</cfif>
		</cfloop>
		<cfreturn arguments.q>
	</cffunction>

	<cffunction name="getVideosBySearch" access="public" returntype="query" output="false">
		<cfargument name="search" type="string" required="true">
		<cfargument name="sort" type="string" required="false" default="relevance">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfargument name="lang" type="string" required="false" default="">
		<cfargument name="author" type="string" required="false" default="">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="pageToken" type="string" required="false" default="">
		<cfargument name="publishedAfter" type="string" required="false" default="">
		<cfargument name="publishedBefore" type="string" required="false" default="">
		<cfset var dates = { after=arguments.publishedAfter, before=arguments.publishedBefore }>
		<cfif isDefined("request.sanitize")>
			<cfset dates = request.sanitize.orderedDates(arguments.publishedAfter, arguments.publishedBefore)>
		<cfelseif isDate(arguments.publishedAfter) AND isDate(arguments.publishedBefore) AND dateCompare(arguments.publishedAfter, arguments.publishedBefore) GT 0>
			<cfset dates.after = arguments.publishedBefore>
			<cfset dates.before = arguments.publishedAfter>
		</cfif>
		<cfset arguments.publishedAfter = dates.after>
		<cfset arguments.publishedBefore = dates.before>
		<cfreturn prefixQuery(getClient().getVideosBySearch(argumentCollection=arguments))>
	</cffunction>

	<cffunction name="getMostViewedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn prefixQuery(getClient().getMostViewedVideos(argumentCollection=arguments))>
	</cffunction>
	<cffunction name="getTopRatedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn prefixQuery(getClient().getTopRatedVideos(argumentCollection=arguments))>
	</cffunction>
	<cffunction name="getMostRecentVideos" access="public" returntype="query" output="false">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn prefixQuery(getClient().getMostRecentVideos(argumentCollection=arguments))>
	</cffunction>
	<cffunction name="getRecentlyFeaturedVideos" access="public" returntype="query" output="false">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn prefixQuery(getClient().getRecentlyFeaturedVideos(argumentCollection=arguments))>
	</cffunction>
	<cffunction name="getMostDiscussedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn prefixQuery(getClient().getMostDiscussedVideos(argumentCollection=arguments))>
	</cffunction>
	<cffunction name="getMostRespondedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn prefixQuery(getClient().getMostRespondedVideos(argumentCollection=arguments))>
	</cffunction>
	<cffunction name="getMostLinkedVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfreturn prefixQuery(getClient().getMostLinkedVideos(argumentCollection=arguments))>
	</cffunction>
	<cffunction name="getTopFavoritesVideos" access="public" returntype="query" output="false">
		<cfargument name="time" type="string" required="false" default="">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn prefixQuery(getClient().getTopFavoritesVideos(argumentCollection=arguments))>
	</cffunction>
	<cffunction name="getMobileVideos" access="public" returntype="query" output="false">
		<cfargument name="startIndex" type="numeric" required="false" default="1">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn prefixQuery(getClient().getMobileVideos(argumentCollection=arguments))>
	</cffunction>
	<cffunction name="getVideosByCategoriesKeywords" access="public" returntype="query" output="false">
		<cfargument name="categories" type="string" required="false" default="">
		<cfargument name="keywords" type="string" required="false" default="">
		<cfreturn prefixQuery(getClient().getVideosByCategoriesKeywords(argumentCollection=arguments))>
	</cffunction>

	<cffunction name="getVideo" access="public" returntype="struct" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfset var s = getClient().getVideo(nativeId(arguments.videoId))>
		<cfif structKeyExists(s, "ID") AND len(trim(s.ID))>
			<cfset s.ID = publicId(s.ID)>
		</cfif>
		<cfreturn s>
	</cffunction>
	<cffunction name="getThumbnail" access="public" returntype="struct" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfreturn getClient().getThumbnail(nativeId(arguments.videoId))>
	</cffunction>
	<cffunction name="getEmbedCode" access="public" returntype="string" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfreturn getClient().getEmbedCode(nativeId(arguments.videoId))>
	</cffunction>
	<cffunction name="getComments" access="public" returntype="query" output="false">
		<cfargument name="commentsurl" type="string" required="true">
		<cfreturn getClient().getComments(nativeId(arguments.commentsurl))>
	</cffunction>
	<cffunction name="getCommentsPage" access="public" returntype="struct" output="false">
		<cfargument name="commentsurl" type="string" required="true">
		<cfargument name="maxResults" type="numeric" required="false" default="10">
		<cfargument name="pageToken" type="string" required="false" default="">
		<cfreturn getClient().getCommentsPage(nativeId(arguments.commentsurl), arguments.maxResults, arguments.pageToken)>
	</cffunction>
	<cffunction name="getCategories" access="public" returntype="array" output="false">
		<cfargument name="regionCode" type="string" required="false" default="US">
		<cfreturn getClient().getCategories(argumentCollection=arguments)>
	</cffunction>
	<cffunction name="getVideosByUser" access="public" returntype="query" output="false">
		<cfargument name="username" type="string" required="true">
		<cfreturn prefixQuery(getClient().getVideosByUser(argumentCollection=arguments))>
	</cffunction>
	<cffunction name="getPlaylists" access="public" returntype="query" output="false">
		<cfargument name="username" type="string" required="true">
		<cfreturn getClient().getPlaylists(argumentCollection=arguments)>
	</cffunction>
	<cffunction name="getPlaylistTitle" access="public" returntype="string" output="false">
		<cfargument name="playlistId" type="string" required="true">
		<cfreturn getClient().getPlaylistTitle(argumentCollection=arguments)>
	</cffunction>
	<cffunction name="getVideosByPlaylistId" access="public" returntype="query" output="false">
		<cfargument name="playlistId" type="string" required="true">
		<cfargument name="maxResults" type="numeric" required="false" default="50">
		<cfreturn prefixQuery(getClient().getVideosByPlaylistId(argumentCollection=arguments))>
	</cffunction>
	<cffunction name="getProfile" access="public" returntype="struct" output="false">
		<cfargument name="username" type="string" required="true">
		<cfreturn getClient().getProfile(argumentCollection=arguments)>
	</cffunction>
	<cffunction name="getMonthDayVideos" access="public" returntype="struct" output="false">
		<cfargument name="year" type="numeric" required="true">
		<cfargument name="month" type="numeric" required="true">
		<cfset var data = getClient().getMonthDayVideos(arguments.year, arguments.month)>
		<cfset var d = 0>
		<cfset var v = 0>
		<cfif source() NEQ "youtube" AND structKeyExists(data, "days")>
			<cfloop from="1" to="#arrayLen(data.days)#" index="d">
				<cfif structKeyExists(data.days[d], "videos")>
					<cfloop from="1" to="#arrayLen(data.days[d].videos)#" index="v">
						<cfset data.days[d].videos[v].id = publicId(data.days[d].videos[v].id)>
					</cfloop>
				</cfif>
			</cfloop>
		</cfif>
		<cfreturn data>
	</cffunction>
	<cffunction name="getQuotaStatus" access="public" returntype="struct" output="false">
		<cfreturn getClient().getQuotaStatus()>
	</cffunction>
	<cffunction name="getApiKey" access="public" returntype="string" output="false">
		<cfreturn getClient().getApiKey()>
	</cffunction>
	<cffunction name="secondsToHms" access="public" returntype="string" output="false">
		<cfargument name="seconds" type="numeric" required="true">
		<cfreturn getClient().secondsToHms(arguments.seconds)>
	</cffunction>

</cfcomponent>
