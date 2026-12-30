<cfsetting showdebugoutput="false">
<cfinclude template="admin/inc/ActivateURL.cfm">
<cfset commentVideoId = "">
<cfset commentPageToken = "">
<cfset commentPageNum = 1>
<cfset commentPageSize = 10>
<cfset commentNextToken = "">
<cfset commentTotal = 0>
<cfset getComment = queryNew("title,content,author,authorurl,published","varchar,varchar,varchar,varchar,varchar")>
<cfif isDefined("url.videoId")>
	<cfset commentVideoId = request.sanitize.videoId(url.videoId)>
</cfif>
<cfset commentTokenRaw = "">
<cfif isDefined("url.pageToken")>
	<cfset commentTokenRaw = trim(url.pageToken)>
	<cfset commentPageToken = request.sanitize.pageToken(commentTokenRaw)>
</cfif>
<cfif isDefined("url.page") AND isNumeric(url.page)>
	<cfset commentPageNum = int(val(url.page))>
</cfif>
<cfif commentPageNum LT 1><cfset commentPageNum = 1></cfif>
<cfif commentPageNum GT 500><cfset commentPageNum = 500></cfif>
<cfif len(commentVideoId)>
	<cftry>
		<cfset _page = application.yt.getCommentsPage(commentVideoId, commentPageSize, commentPageToken)>
		<cfset getComment = _page.comments>
		<cfset commentNextToken = _page.nextPageToken>
		<cfcatch>
			<cflog file="videoscript" type="error" text="comments.cfm: #cfcatch.message#">
			<cfset getComment = queryNew("title,content,author,authorurl,published","varchar,varchar,varchar,varchar,varchar")>
			<cfset commentNextToken = "">
		</cfcatch>
	</cftry>
</cfif>
<cfif NOT len(commentVideoId) OR (len(commentTokenRaw) AND NOT len(commentPageToken))>
	<div class="alert alert-warning py-2 small mb-0">Could not load comments.</div>
<cfelse>
	<cfinclude template="includes/_comment_list.cfm">
</cfif>
