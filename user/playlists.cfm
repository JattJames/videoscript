<cfsetting enablecfoutputonly="false">
<cfprocessingdirective pageencoding="utf-8">
<cfif NOT request.isLoggedIn>
	<cflocation url="#request.absoluteURL#auth/login.cfm" addtoken="false" statuscode="302">
</cfif>

<cfparam name="form.new_playlist" default="">
<cfparam name="form.playlist_name" default="">
<cfparam name="form.delete_playlist" default="0">
<cfparam name="form.remove" default="0">
<cfparam name="form.playlist_id" default="0">
<cfset userId = session.user.id>
<cfset playlistError = "">

<cfif cgi.request_method EQ "POST">
	<cfif NOT request.sanitize.validateCsrf()>
		<cfset playlistError = "Invalid request. Please try again.">
	<cfelse>
		<cfif val(form.remove) GT 0>
			<cfset request.userService.removeFromPlaylist(val(form.remove), userId)>
			<cfif val(form.playlist_id) GT 0>
				<cflocation url="#request.absoluteURL#user/playlists.cfm?id=#val(form.playlist_id)#" addtoken="false" statuscode="302">
			</cfif>
			<cflocation url="#request.absoluteURL#user/playlists.cfm" addtoken="false" statuscode="302">
		</cfif>
		<cfif val(form.delete_playlist) GT 0>
			<cfset request.userService.deletePlaylist(val(form.delete_playlist), userId)>
			<cflocation url="#request.absoluteURL#user/playlists.cfm" addtoken="false" statuscode="302">
		</cfif>
		<cfif form.new_playlist EQ "Create">
			<cfset local.pname = request.sanitize.plain(form.playlist_name, 200)>
			<cfif len(local.pname)>
				<cfset request.userService.createPlaylist(userId, local.pname)>
				<cflocation url="#request.absoluteURL#user/playlists.cfm" addtoken="false" statuscode="302">
			<cfelse>
				<cfset playlistError = "Enter a playlist name.">
			</cfif>
		</cfif>
	</cfif>
</cfif>

<cfset playlists = request.userService.getPlaylists(userId)>
<cfset showPlaylistId = isDefined("url.id") AND url.id GT 0 ? val(url.id) : 0>
<cfset playlistItems = queryNew("id,video_id,video_title,added_at")>
<cfset playlistName = "">
<cfif showPlaylistId GT 0>
	<cfset playlistItems = request.userService.getPlaylistItems(showPlaylistId, userId)>
	<cfset found = false>
	<cfloop query="playlists"><cfif playlists.id EQ showPlaylistId><cfset playlistName = playlists.name><cfset found = true><cfbreak></cfif></cfloop>
	<cfif NOT found><cfset showPlaylistId = 0></cfif>
</cfif>

<cfset request.assets.addBootstrapFamms()>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="utf-8">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<cfinclude template="../meta.cfm">
	<cfoutput>#request.assets.renderHead()#</cfoutput>
</head>
<body class="d-flex flex-column min-vh-100">
<cfinclude template="../header.cfm">
<section class="vs-hero py-3">
	<div class="container">
		<h1 class="mb-0">My playlists</h1>
		<p class="lead mb-0">Save videos and organize them into playlists.</p>
	</div>
</section>
<main class="container flex-grow-1 mb-4">
	<cfif len(playlistError)><div class="alert alert-danger"><cfoutput>#encodeForHtml(playlistError)#</cfoutput></div></cfif>
	<div class="row">
		<div class="col-lg-4 mb-4">
			<div class="card shadow-sm">
				<div class="card-header vs-card-header">Playlists</div>
				<div class="card-body">
					<form method="post" action="playlists.cfm" class="mb-3 needs-validation" novalidate>
						<cfinclude template="../includes/_csrf.cfm">
						<input type="hidden" name="new_playlist" value="Create">
						<div class="input-group">
							<input type="text" class="form-control" name="playlist_name" placeholder="New playlist name" maxlength="200" required>
							<button type="submit" class="btn btn-primary">Create</button>
						</div>
						<div class="invalid-feedback">Enter a playlist name.</div>
					</form>
					<ul class="list-group list-group-flush">
						<cfoutput query="playlists">
							<li class="list-group-item d-flex justify-content-between align-items-center px-0 <cfif showPlaylistId EQ id>active</cfif>">
								<a href="playlists.cfm?id=#id#" class="text-decoration-none flex-grow-1">#encodeForHtml(name)#</a>
								<span class="badge bg-secondary">#item_count#</span>
								<form method="post" action="playlists.cfm" class="d-inline" data-confirm="Delete this playlist?">
									<cfinclude template="../includes/_csrf.cfm">
									<input type="hidden" name="delete_playlist" value="#id#">
									<button type="submit" class="btn btn-sm btn-outline-danger ms-1">x</button>
								</form>
							</li>
						</cfoutput>
					</ul>
				</div>
			</div>
		</div>
		<div class="col-lg-8">
			<cfif showPlaylistId EQ 0>
				<div class="card shadow-sm">
					<div class="card-body text-center text-muted py-5">
						Select a playlist or create one to see saved videos.
					</div>
				</div>
			<cfelse>
				<div class="card shadow-sm">
					<div class="card-header vs-card-header d-flex justify-content-between align-items-center">
						<span><cfoutput>#encodeForHtml(playlistName)#</cfoutput></span>
						<cfoutput><a href="#request.absoluteURL#user/playlists.cfm" class="btn btn-sm btn-light">All playlists</a></cfoutput>
					</div>
					<div class="card-body p-0">
						<cfif playlistItems.recordCount EQ 0>
							<p class="text-muted text-center py-4 mb-0">No videos in this playlist. Save videos from the site to add them.</p>
						<cfelse>
							<ul class="list-group list-group-flush">
								<cfoutput query="playlistItems">
									<li class="list-group-item d-flex justify-content-between align-items-center">
										<a href="#request.absoluteURL#videos.cfm?action=show&ID=#encodeForUrl(video_id)#" class="text-decoration-none">#encodeForHtml(len(video_title) ? video_title : video_id)#</a>
										<form method="post" action="playlists.cfm">
											<cfinclude template="../includes/_csrf.cfm">
											<input type="hidden" name="playlist_id" value="#showPlaylistId#">
											<input type="hidden" name="remove" value="#id#">
											<button type="submit" class="btn btn-sm btn-outline-danger">Remove</button>
										</form>
									</li>
								</cfoutput>
							</ul>
						</cfif>
					</div>
				</div>
			</cfif>
		</div>
	</div>
</main>
<cfinclude template="../footer.cfm">
</body>
</html>
