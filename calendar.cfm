<cfsetting showdebugoutput="false" requesttimeout="180">
<cfheader name="Content-Type" value="application/json; charset=utf-8">
<cfset calYear = year(now())>
<cfset calMonth = month(now())>
<cfif isDefined("url.year") AND isNumeric(url.year)><cfset calYear = int(val(url.year))></cfif>
<cfif isDefined("url.month") AND isNumeric(url.month)><cfset calMonth = int(val(url.month))></cfif>
<cfif calYear LT 2005 OR calYear GT year(now()) OR calMonth LT 1 OR calMonth GT 12>
	<cfoutput>#serializeJSON({ "ok" = false, "message" = "Could not load calendar." })#</cfoutput>
	<cfabort>
</cfif>
<cfset cacheKey = "cal-" & application.yt.source() & "-" & calYear & "-" & calMonth>
<cfset cached = "">
<cfset calData = "">
<cftry>
	<cflock name="vs_calendar_#cacheKey#" type="exclusive" timeout="180">
		<cfif structKeyExists(application, "calendarCache") AND structKeyExists(application.calendarCache, cacheKey)>
			<cfset cached = application.calendarCache[cacheKey]>
		</cfif>
		<cfif isStruct(cached) AND structKeyExists(cached, "saved") AND dateDiff("n", cached.saved, now()) LT 60 AND structKeyExists(cached, "data")>
			<cfset calData = cached.data>
		<cfelse>
			<cfset calData = application.yt.getMonthDayVideos(calYear, calMonth)>
			<cfif NOT structKeyExists(application, "calendarCache") OR NOT isStruct(application.calendarCache)>
				<cfset application.calendarCache = structNew()>
			</cfif>
			<cfset application.calendarCache[cacheKey] = { "saved" = now(), "data" = calData }>
		</cfif>
	</cflock>
	<cfoutput>#serializeJSON(calData)#</cfoutput>
	<cfcatch>
		<cflog file="videoscript" type="error" text="calendar.cfm: #cfcatch.message#">
		<cfoutput>#serializeJSON({ "ok" = false, "message" = "Could not load calendar." })#</cfoutput>
	</cfcatch>
</cftry>
