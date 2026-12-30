<cfsetting enablecfoutputonly="false">
<cfprocessingdirective pageencoding="utf-8">
<cfparam name="form.register" default="">
<cfparam name="form.email" default="">
<cfparam name="form.password" default="">
<cfparam name="form.display_name" default="">
<cfset request.assets.addBootstrapFamms()>

<cfif request.isLoggedIn>
	<cflocation url="#request.absoluteURL#user/profile.cfm" addtoken="false" statuscode="302">
</cfif>

<cfset regResult = { success = false, message = "" }>
<cfif form.register EQ "Register">
	<cfif NOT request.sanitize.validateCsrf()>
		<cfset regResult.message = "Invalid request. Please try again.">
	<cfelse>
		<cfset local.emailAddr = request.sanitize.email(form.email)>
		<cfset local.display = request.sanitize.plain(form.display_name, 80)>
		<cfif NOT len(local.emailAddr) OR len(form.password) LT 6>
			<cfset regResult.message = "Enter a valid email and a password of at least 6 characters.">
		<cfelse>
			<cfset regResult = request.userService.register(local.emailAddr, form.password, local.display)>
			<cfif regResult.success>
				<cftry>
					<cf_email to="#regResult.user.email#" from="#request.w#" subject="Welcome to Video Hub" template="welcome" welcomeDisplayName="#encodeForHtml(regResult.user.display_name)#" siteName="Video Hub" siteUrl="#request.absoluteURL#" donotsend="false">
					<cfcatch></cfcatch>
				</cftry>
				<cfset session.user = regResult.user>
				<cflocation url="#request.absoluteURL#user/profile.cfm" addtoken="false" statuscode="302">
			</cfif>
		</cfif>
	</cfif>
</cfif>

<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="utf-8">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<cfinclude template="../meta.cfm">
	<cfoutput>#request.assets.renderHead()#</cfoutput>
</head>
<cfoutput>
<body class="d-flex flex-column min-vh-100">
	<header class="vs-auth-hero">
		<div class="container text-center">
			<button type="button" class="btn btn-outline-light btn-sm vs-theme-toggle mb-2" aria-label="Toggle light/dark theme"><span class="vs-theme-icon">&##9728;</span></button>
			<h1 class="mb-0">Create account</h1>
			<p class="lead mb-0">Save playlists and preferences</p>
		</div>
	</header>
	<main class="container flex-grow-1 d-flex align-items-center justify-content-center py-5">
		<div class="card vs-auth-card shadow-sm w-100">
			<div class="card-body p-4">
				<cfif len(regResult.message)>
					<div class="alert alert-danger">#encodeForHtml(regResult.message)#</div>
				</cfif>
				<form method="post" action="register.cfm" class="needs-validation" novalidate>
					<cfinclude template="../includes/_csrf.cfm">
					<input type="hidden" name="register" value="Register">
					<div class="mb-3">
						<label for="email" class="form-label">Email</label>
						<input type="email" class="form-control" name="email" id="email" value="#encodeForHtmlAttribute(form.email)#" maxlength="190" required autofocus>
						<div class="invalid-feedback">Enter a valid email.</div>
					</div>
					<div class="mb-3">
						<label for="password" class="form-label">Password</label>
						<input type="password" class="form-control" name="password" id="password" minlength="6" required>
						<div class="form-text">At least 6 characters.</div>
						<div class="invalid-feedback">Password must be at least 6 characters.</div>
					</div>
					<div class="mb-3">
						<label for="display_name" class="form-label">Display name</label>
						<input type="text" class="form-control" name="display_name" id="display_name" value="#encodeForHtmlAttribute(form.display_name)#" maxlength="80" placeholder="Optional">
					</div>
					<button type="submit" class="btn btn-primary w-100 mb-2">Register</button>
					<p class="text-center small text-muted mb-0">
						Already have an account? <a href="login.cfm">Sign in</a>
					</p>
				</form>
			</div>
		</div>
	</main>
	<footer class="py-3 border-top">
		<div class="container text-center">
			<a href="#request.absoluteURL#index.cfm" class="text-decoration-none">Back to site</a>
		</div>
	</footer>
</body>
</cfoutput>
</html>
