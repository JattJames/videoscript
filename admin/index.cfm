<cfsetting enablecfoutputonly="false">
<cfprocessingdirective pageencoding="utf-8">
<cfif NOT request.isAdmin>
	<cflocation url="#request.absoluteURL#auth/login.cfm" addtoken="false" statuscode="302">
</cfif>
<cfset request.assets.addBootstrapFamms()>
<cfset adminTitle = "Dashboard">
<cfset adminLead = "Site status and shortcuts for video source, users, and languages.">
<cfset adminNav = "home">
<cfset adminUserCount = 0>
<cfset adminLangCount = 0>
<cfset adminSourceLabel = request.videoSourceLabel>
<cfset adminSourceReady = request.youtubeApiConfigured>
<cftry>
	<cfset adminUserCount = request.userService.listUsers().recordCount>
	<cfcatch>
		<cfset adminUserCount = 0>
	</cfcatch>
</cftry>
<cftry>
	<cfset adminLangCount = request.i18n.getLanguages(false).recordCount>
	<cfcatch>
		<cfset adminLangCount = 0>
	</cfcatch>
</cftry>
<cfinclude template="../includes/_admin_start.cfm">
		<div class="row g-3 mb-4">
			<div class="col-md-4">
				<div class="card vs-admin-card vs-admin-stat">
					<div class="card-body">
						<div class="vs-admin-stat-icon">API</div>
						<div>
							<p class="vs-admin-stat-label mb-1">Active source</p>
							<p class="vs-admin-stat-value mb-0"><cfoutput>#encodeForHtml(adminSourceLabel)#</cfoutput></p>
							<p class="small text-muted mb-0"><cfif adminSourceReady>Configured<cfelse>Needs credentials</cfif></p>
						</div>
					</div>
				</div>
			</div>
			<div class="col-md-4">
				<div class="card vs-admin-card vs-admin-stat">
					<div class="card-body">
						<div class="vs-admin-stat-icon">USR</div>
						<div>
							<p class="vs-admin-stat-label mb-1">Users</p>
							<p class="vs-admin-stat-value mb-0"><cfoutput>#val(adminUserCount)#</cfoutput></p>
							<p class="small text-muted mb-0">Accounts on this site</p>
						</div>
					</div>
				</div>
			</div>
			<div class="col-md-4">
				<div class="card vs-admin-card vs-admin-stat">
					<div class="card-body">
						<div class="vs-admin-stat-icon">LNG</div>
						<div>
							<p class="vs-admin-stat-label mb-1">Languages</p>
							<p class="vs-admin-stat-value mb-0"><cfoutput>#val(adminLangCount)#</cfoutput></p>
							<p class="small text-muted mb-0">Translation sets</p>
						</div>
					</div>
				</div>
			</div>
		</div>

		<div class="row g-3">
			<div class="col-lg-4">
				<a href="video-api.cfm" class="card vs-admin-card vs-admin-tile">
					<div class="card-body">
						<p class="vs-admin-tile-kicker mb-2">Catalog</p>
						<h2>Video API source</h2>
						<p class="text-muted mb-3">Choose YouTube, Vimeo, or Dailymotion. Only one source is active.</p>
						<span class="btn btn-primary btn-sm">Open settings</span>
					</div>
				</a>
			</div>
			<div class="col-lg-4">
				<a href="users.cfm" class="card vs-admin-card vs-admin-tile">
					<div class="card-body">
						<p class="vs-admin-tile-kicker mb-2">Accounts</p>
						<h2>Users &amp; managers</h2>
						<p class="text-muted mb-3">Create, edit, suspend users, and reset video views.</p>
						<span class="btn btn-primary btn-sm">Manage users</span>
					</div>
				</a>
			</div>
			<div class="col-lg-4">
				<a href="languages.cfm" class="card vs-admin-card vs-admin-tile">
					<div class="card-body">
						<p class="vs-admin-tile-kicker mb-2">Content</p>
						<h2>Languages</h2>
						<p class="text-muted mb-3">Add languages and translatable strings for the site.</p>
						<span class="btn btn-primary btn-sm">Edit languages</span>
					</div>
				</a>
			</div>
		</div>
<cfinclude template="../includes/_admin_end.cfm">
