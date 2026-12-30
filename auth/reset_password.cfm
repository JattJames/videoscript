<cfsetting enablecfoutputonly="false">
<cfparam name="url.token" default="">
<cfparam name="form.token" default="#url.token#">
<cfparam name="form.password" default="">
<cfparam name="form.confirm" default="">
<cfparam name="form.submit" default="">
<cfset request.assets.addBootstrapFamms()>
<cfset userId = request.userService.getUserIdFromResetToken(len(trim(url.token)) ? url.token : form.token)>
<cfset done = false>
<cfset errMsg = "">
<cfif userId GT 0 AND form.submit EQ "Set new password">
	<cfif NOT request.sanitize.validateCsrf()>
		<cfset errMsg = "Invalid request. Please try again.">
	<cfelseif form.password NEQ form.confirm>
		<cfset errMsg = "Passwords do not match.">
	<cfelseif len(form.password) LT 6>
		<cfset errMsg = "Password must be at least 6 characters.">
	<cfelse>
		<cfset request.userService.setPassword(userId, form.password)>
		<cfset _user = request.userService.getUserById(userId)>
		<cf_email to="#_user.email#" from="#request.w#" subject="Your password was reset" template="password_reset" userName="#encodeForHtml(_user.display_name)#" siteName="Video Hub" siteUrl="#request.absoluteURL#" donotsend="false">
		<cflocation url="login.cfm?reset=1" addtoken="false" statuscode="302">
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
<body class="d-flex flex-column min-vh-100">
	<header class="vs-auth-hero">
		<div class="container text-center">
			<button type="button" class="btn btn-outline-light btn-sm vs-theme-toggle mb-2" aria-label="Toggle light/dark theme"><span class="vs-theme-icon">&#9728;</span></button>
			<h1 class="mb-0">Set new password</h1>
			<p class="lead mb-0">Choose a new password for your account</p>
		</div>
	</header>
	<main class="container flex-grow-1 d-flex align-items-center justify-content-center py-5">
		<div class="card vs-auth-card shadow-sm w-100">
			<div class="card-body p-4">
				<cfif userId EQ 0>
					<div class="alert alert-warning">This reset link is invalid or has expired. <a href="forgot_password.cfm">Request a new link</a>.</div>
					<p class="mb-0"><a href="login.cfm">Back to sign in</a></p>
				<cfelse>
					<cfif len(errMsg)><div class="alert alert-danger"><cfoutput>#encodeForHtml(errMsg)#</cfoutput></div></cfif>
					<cfoutput>
					<form method="post" action="reset_password.cfm" class="needs-validation" novalidate>
						<cfinclude template="../includes/_csrf.cfm">
						<input type="hidden" name="token" value="#encodeForHtmlAttribute(url.token)#">
						<input type="hidden" name="submit" value="Set new password">
						<div class="mb-3">
							<label for="password" class="form-label">New password</label>
							<input type="password" class="form-control" name="password" id="password" minlength="6" required autofocus>
							<div class="invalid-feedback">Password must be at least 6 characters.</div>
						</div>
						<div class="mb-3">
							<label for="confirm" class="form-label">Confirm password</label>
							<input type="password" class="form-control" name="confirm" id="confirm" minlength="6" required>
							<div class="invalid-feedback">Confirm your password.</div>
						</div>
						<button type="submit" class="btn btn-primary w-100 mb-2">Set new password</button>
						<p class="text-center small text-muted mb-0"><a href="login.cfm">Back to sign in</a></p>
					</form>
					</cfoutput>
				</cfif>
			</div>
		</div>
	</main>
	<footer class="py-3 border-top">
		<div class="container text-center">
			<cfoutput><a href="#request.absoluteURL#index.cfm" class="text-decoration-none">Back to site</a></cfoutput>
		</div>
	</footer>
</body>
</html>
