<cfsetting enablecfoutputonly="false">
<cfprocessingdirective pageencoding="utf-8">
<cfparam name="form.login" default="">
<cfparam name="form.email" default="">
<cfparam name="form.password" default="">
<cfset request.assets.addBootstrapFamms()>

<cfif request.isLoggedIn>
	<cflocation url="#request.absoluteURL#user/profile.cfm" addtoken="false" statuscode="302">
</cfif>

<cfparam name="url.reset" default="0">
<cfset loginResult = { success = false, message = "" }>
<cfif form.login EQ "Login">
	<cfif NOT request.sanitize.validateCsrf()>
		<cfset loginResult.message = "Invalid request. Please try again.">
	<cfelseif len(trim(form.email)) AND len(trim(form.password))>
		<cfset loginResult = request.userService.login(request.sanitize.plain(form.email, 190), form.password)>
		<cfif loginResult.success>
			<cfset session.user = loginResult.user>
			<cflocation url="#request.absoluteURL#user/profile.cfm" addtoken="false" statuscode="302">
		</cfif>
	<cfelse>
		<cfset loginResult.message = "Enter your email/username and password.">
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
			<h1 class="mb-0">Sign in</h1>
			<p class="lead mb-0">Access your account and playlists</p>
		</div>
	</header>
	<main class="container flex-grow-1 d-flex align-items-center justify-content-center py-5">
		<div class="card vs-auth-card shadow-sm w-100">
			<div class="card-body p-4">
				<cfif url.reset EQ 1><div class="alert alert-success">Your password has been reset. You can sign in now.</div></cfif>
				<cfif len(loginResult.message)>
					<div class="alert alert-danger">#encodeForHtml(loginResult.message)#</div>
				</cfif>
				<form method="post" action="login.cfm" class="needs-validation" novalidate>
					<cfinclude template="../includes/_csrf.cfm">
					<input type="hidden" name="login" value="Login">
					<div class="mb-3">
						<label for="email" class="form-label">Email or username</label>
						<input type="text" class="form-control" name="email" id="email" value="#encodeForHtmlAttribute(form.email)#" maxlength="190" required autofocus>
						<div class="invalid-feedback">Enter your email or username.</div>
					</div>
					<div class="mb-3">
						<label for="password" class="form-label">Password</label>
						<input type="password" class="form-control" name="password" id="password" required>
						<div class="invalid-feedback">Enter your password.</div>
					</div>
					<button type="submit" class="btn btn-primary w-100 mb-2">Sign in</button>
					<p class="text-center small text-muted mb-0">
						<a href="forgot_password.cfm">Forgot password?</a> &middot; Don't have an account? <a href="register.cfm">Register</a>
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
