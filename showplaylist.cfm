<cfsetting showdebugoutput="false">
<cfparam name="url.list" default="">
<cfset playlistTitle = "">
<cfset playlistVideos = queryNew("ID,title,thumbnail_url,thumbnail_width,thumbnail_height,author,authorurl,averagerating,numratings,viewcount,duration,durationFormatted,categories,commentsurl,keywords,published,updated,description,content,numcomments,total", "varchar,varchar,varchar,integer,integer,varchar,varchar,decimal,integer,varchar,integer,varchar,varchar,varchar,varchar,varchar,varchar,varchar,varchar,integer,integer")>
<cfif len(trim(url.list))>
	<cfset playlistTitle = application.yt.getPlaylistTitle(trim(url.list))>
	<cfset playlistVideos = application.yt.getVideosByPlaylistId(trim(url.list), 50)>
</cfif>
<cfinclude template="paging.cfm">
<cfoutput>
<div class="mb-3">
	<cfif len(trim(url.list))>
		<h5 class="mb-2">#encodeForHtml(len(playlistTitle) ? playlistTitle : "YouTube Playlist")#</h5>
		<cfif playlistVideos.recordCount>
			<p class="text-muted small mb-2">Displaying #pagination.getStartRow()# to #pagination.getMaxRows()# of #playlistVideos.total# videos</p>
			#pagination.getRenderedHTML()#
			<div class="row vs-video-grid g-3 mb-4">
				<cfoutput query="playlistVideos" startrow="#pagination.getStartRow()#" maxrows="#pagination.getMaxRows()#">
					<div class="col-6 col-md-4 col-lg-3"><cfinclude template="includes/_video_card.cfm"></div>
				</cfoutput>
			</div>
		<cfelse>
			<div class="text-center py-5">
				<img src="images/smilo.png" alt="" class="mb-2 vs-empty-img">
				<p class="text-muted mb-0">No videos in this playlist or playlist not found.</p>
				<p class="small text-muted mt-2">Check the playlist ID or try another from the sidebar.</p>
			</div>
		</cfif>
	<cfelse>
		<div class="text-center py-5">
			<img src="images/smilo.png" alt="" class="mb-2 vs-empty-img">
			<p class="text-muted mb-0">No playlist specified.</p>
			<p class="small text-muted mt-2">Choose a playlist from the YouTube sidebar (Enter username, click Fetch, then click a playlist).</p>
		</div>
	</cfif>
</div>
</cfoutput>
