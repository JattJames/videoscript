<cfsetting enablecfoutputonly="false">
<cfif NOT isDefined("session.user") OR NOT structKeyExists(session.user, "id")>
	<cflocation url="#request.absoluteURL#auth/login.cfm" addtoken="false" statuscode="302">
</cfif>

<cfparam name="form.save_profile" default="">
<cfparam name="form.display_name" default="">
<cfparam name="form.theme_id" default="">
<cfparam name="form.language_id" default="">
<cfparam name="form.bio" default="">
<cfparam name="form.firstname" default="">
<cfparam name="form.lastname" default="">
<cfset userId = session.user.id>
<cfset userRow = request.userService.getUserById(userId)>
<cfset playlists = request.userService.getPlaylists(userId)>
<cfset profileError = "">
<cftry>
	<cfset themes = createObject("component", "admin.com.themes").getThemes()>
	<cfcatch>
		<cfset themes = queryNew("themeid,themename")>
	</cfcatch>
</cftry>
<cfset languages = request.i18n.getLanguages()>

<cfif form.save_profile EQ "Save">
	<cfif NOT request.sanitize.validateCsrf()>
		<cfset profileError = "Invalid request. Please try again.">
	<cfelse>
		<cfset local.display = request.sanitize.plain(form.display_name, 80)>
		<cfset local.bio = request.sanitize.safeHtml(form.bio, 500)>
		<cfset local.first = request.sanitize.plain(form.firstname, 80)>
		<cfset local.last = request.sanitize.plain(form.lastname, 80)>
		<cfset request.userService.updateProfile(userId, local.display, val(form.theme_id), val(form.language_id), local.bio, local.first, local.last)>
		<cfset session.user.display_name = local.display>
		<cflocation url="#request.absoluteURL#user/profile.cfm?saved=1" addtoken="false" statuscode="302">
	</cfif>
</cfif>

<cfset request.assets.addBootstrapFamms()>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="utf-8">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<cfinclude template="../meta.cfm">
	<cfset request.assets.addBootstrapFamms()>
	<cfoutput>#request.assets.renderHead()#</cfoutput>
</head>
<cfoutput>
<body class="d-flex flex-column min-vh-100">
<cfinclude template="../header.cfm">
<section class="vs-hero py-3">
	<div class="container">
		<h1 class="mb-0">My profile</h1>
		<p class="lead mb-0">Update your preferences and saved playlists.</p>
	</div>
</section>
<main class="container flex-grow-1 mb-4">
	<cfif isDefined("url.saved") AND url.saved EQ "1">
		<div class="alert alert-success">Profile saved.</div>
	</cfif>
	<cfif len(profileError)><div class="alert alert-danger">#encodeForHtml(profileError)#</div></cfif>
	<div class="row">
		<div class="col-lg-8">
			<div class="card shadow-sm mb-4">
				<div class="card-header vs-card-header">Profile</div>
				<div class="card-body">
					<form method="post" action="profile.cfm" class="needs-validation" novalidate>
						<cfinclude template="../includes/_csrf.cfm">
						<input type="hidden" name="save_profile" value="Save">
						<div class="row g-2">
							<div class="col-md-6 mb-3">
								<label for="firstname" class="form-label">First name</label>
								<input type="text" class="form-control" name="firstname" id="firstname" value="#encodeForHtmlAttribute(userRow.recordCount AND len(userRow.firstname) ? userRow.firstname : '')#" placeholder="Optional">
							</div>
							<div class="col-md-6 mb-3">
								<label for="lastname" class="form-label">Last name</label>
								<input type="text" class="form-control" name="lastname" id="lastname" value="#encodeForHtmlAttribute(userRow.recordCount AND len(userRow.lastname) ? userRow.lastname : '')#" placeholder="Optional">
							</div>
						</div>
						<div class="mb-3">
							<label for="display_name" class="form-label">Display name</label>
							<input type="text" class="form-control" name="display_name" id="display_name" value="#encodeForHtmlAttribute(userRow.recordCount ? userRow.display_name : '')#" placeholder="Optional">
						</div>
						<div class="mb-3">
							<label class="form-label">Email</label>
							<p class="form-control-plaintext text-muted">#encodeForHtml(userRow.email)#</p>
						</div>
						<div class="mb-3 vs-field-wrap">
							<label for="bio" class="form-label">Bio</label>
							<cfinclude template="../includes/_editor_toggle.cfm">
							<textarea class="form-control vs-rich-text" name="bio" id="bio" rows="4" maxlength="500" data-count="1" data-maxlength="500" data-maxwords="80">#encodeForHtml(userRow.recordCount AND structKeyExists(userRow, 'bio') AND len(userRow.bio) ? userRow.bio : '')#</textarea>
							<div class="vs-char-count" aria-live="polite"></div>
						</div>
						<cfif themes.recordCount>
						<div class="mb-3">
							<label for="theme_id" class="form-label">Theme (colors)</label>
							<select class="form-select" name="theme_id" id="theme_id">
								<option value="">— Default —</option>
								<cfloop query="themes">
									<option value="#themeid#" <cfif userRow.recordCount AND userRow.theme_id EQ themeid>selected</cfif>>#encodeForHtml(themename)#</option>
								</cfloop>
							</select>
						</div>
						</cfif>
						<cfif languages.recordCount>
						<div class="mb-3">
							<label for="language_id" class="form-label">Language</label>
							<select class="form-select" name="language_id" id="language_id">
								<option value="">— Default —</option>
								<cfloop query="languages">
									<option value="#id#" <cfif userRow.recordCount AND userRow.language_id EQ id>selected</cfif>>#encodeForHtml(name)# (#code#)</option>
								</cfloop>
							</select>
						</div>
						</cfif>
						<button type="submit" class="btn btn-primary">Save profile</button>
					</form>
				</div>
			</div>
		</div>
		<div class="col-lg-4">
			<div class="card shadow-sm mb-4">
				<div class="card-header vs-card-header">My playlists</div>
				<div class="card-body">
					<cfif playlists.recordCount EQ 0>
						<p class="text-muted mb-0">No playlists yet. Save videos from the site to create one.</p>
					<cfelse>
						<ul class="list-group list-group-flush">
							<cfloop query="playlists">
								<li class="list-group-item d-flex justify-content-between align-items-center px-0">
									<a href="#request.absoluteURL#user/playlists.cfm?id=#id#" class="text-decoration-none">#encodeForHtml(name)#</a>
									<span class="badge bg-secondary">#item_count#</span>
								</li>
							</cfloop>
						</ul>
					</cfif>
					<cfoutput><a href="#request.absoluteURL#user/playlists.cfm" class="btn btn-outline-primary btn-sm mt-2">Manage playlists</a></cfoutput>
				</div>
			</div>
		</div>
	</div>
</main>
<cfinclude template="../footer.cfm">
</body>
</cfoutput>
</html>
