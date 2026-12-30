<cfsetting enablecfoutputonly="false" showdebugoutput="false">
<cfparam name="url.view" default="">
<cfset view = request.sanitize.plain(url.view, 80)>
<cfset channelId = view>
<cfif len(view)>
	<!--- If user entered @username, resolve to channel ID via channels.list (forUsername) --->
	<cfif left(view, 1) EQ "@">
		<cfset view = replace(view, "@", "")>
	</cfif>
	<cfif NOT (len(view) GT 2 AND (left(view, 2) EQ "UC" OR left(view, 2) EQ "UU"))>
		<cfset profile = application.yt.getProfile(view)>
		<cfif structKeyExists(profile, "items") AND isArray(profile.items) AND arrayLen(profile.items) GT 0 AND structKeyExists(profile.items[1], "id")>
			<cfset channelId = profile.items[1].id>
		</cfif>
	</cfif>
	<cfset pl = application.yt.getPlaylists(channelId)>
<cfelse>
	<cfset pl = queryNew("url,title,playlistId", "varchar,varchar,varchar")>
</cfif>
<cfoutput>
<cfif pl.recordCount>
<ul class="list-unstyled mb-0 small">
<cfloop query="pl">
	<li class="mb-1"><a href="#request.absoluteURL#videos.cfm?action=showplaylist&amp;list=#encodeForUrl(pl.url)#">#encodeForHtml(pl.title)#</a></li>
</cfloop>
</ul>
<cfelse>
	<p class="text-muted small mb-0">No playlists found. Enter a YouTube channel ID (e.g. UC...) or username (e.g. @alexa).</p>
</cfif>
</cfoutput>
