<cfsetting enablecfoutputonly="false">
<cfparam name="form.email" default="">
<cfparam name="form.submit" default="">
<cfset request.assets.addBootstrapFamms()>
<cfset resetSent = false>
<cfset resetError = "">
<cfif form.submit EQ "Send reset link">
	<cfif NOT request.sanitize.validateCsrf()>
		<cfset resetError = "Invalid request. Please try again.">
	<cfelse>
		<cfset local.emailAddr = request.sanitize.email(form.email)>
		<cfif len(local.emailAddr)>
			<cfset resetResult = request.userService.createPasswordResetToken(local.emailAddr)>
			<cfif resetResult.success>
				<cfset resetLink = request.absoluteURL & "auth/reset_password.cfm?token=" & encodeForUrl(resetResult.token)>
				<cf_email to="#resetResult.email#" from="#request.w#" subject="Reset your password" template="forgot_password" resetLink="#resetLink#" siteName="Video Hub" siteUrl="#request.absoluteURL#" donotsend="false">
			</cfif>
		</cfif>
		<cfset resetSent = true>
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
			<h1 class="mb-0">Forgot password</h1>
			<p class="lead mb-0">We'll send you a link to reset it</p>
		</div>
	</header>
	<main class="container flex-grow-1 d-flex align-items-center justify-content-center py-5">
		<div class="card vs-auth-card shadow-sm w-100">
			<div class="card-body p-4">
				<cfif len(resetError)><div class="alert alert-danger"><cfoutput>#encodeForHtml(resetError)#</cfoutput></div></cfif>
				<cfif resetSent>
					<div class="alert alert-success">If an account exists for that email, we've sent a reset link. Check your inbox and spam folder. The link expires in 1 hour.</div>
					<p class="mb-0"><a href="login.cfm">Back to sign in</a></p>
				<cfelse>
					<cfoutput>
					<form method="post" action="forgot_password.cfm" class="needs-validation" novalidate>
						<cfinclude template="../includes/_csrf.cfm">
						<input type="hidden" name="submit" value="Send reset link">
						<div class="mb-3">
							<label for="email" class="form-label">Email address</label>
							<input type="email" class="form-control" name="email" id="email" value="#encodeForHtmlAttribute(form.email)#" maxlength="190" required autofocus>
							<div class="invalid-feedback">Enter a valid email.</div>
						</div>
						<button type="submit" class="btn btn-primary w-100 mb-2">Send reset link</button>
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
