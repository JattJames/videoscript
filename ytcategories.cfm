<cfsetting showdebugoutput="false">
<cfset youtubeCategories = application.yt.getCategories()>
<cfset seenCategories = structNew()>
<nav class="vs-cat-list" aria-label="Video categories">
<cfloop array="#youtubeCategories#" index="i">
	<cfset catName = trim(i)>
	<cfif len(catName) AND NOT structKeyExists(seenCategories, lcase(catName))>
		<cfset seenCategories[lcase(catName)] = true>
		<cfoutput>
		<a href="videos.cfm?action=categories&amp;catname=#encodeForUrl(catName)#&amp;ID=0" title="#encodeForHtmlAttribute(catName)#">#encodeForHtml(catName)#</a>
		</cfoutput>
	</cfif>
</cfloop>
</nav>
