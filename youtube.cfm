<cfsetting showdebugoutput="false">
<ul id="countrytabs" class="shadetabs">
<li><a href="ytcategories.cfm" class="selected">Categories</a></li>
<cfif request.videoSource EQ "youtube">
<li><a href="ytplaylist.cfm">Playlists</a></li>
</cfif>
</ul>
<div id="countrydivcontainer" class="vs-tab-panel"></div>
