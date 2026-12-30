<cfsetting enablecfoutputonly="false">
<cfparam name="form.contact_name" default="">
<cfparam name="form.contact_email" default="">
<cfparam name="form.contact_message" default="">
<cfparam name="form.submit" default="">
<cfparam name="url.sent" default="0">
<cfset request.assets.addBootstrapFamms()>
<cfset contactSent = false>
<cfset contactError = "">
<cfset local.loggedIn = request.isLoggedIn>
<cfif form.submit EQ "Send">
	<cfif NOT request.sanitize.validateCsrf()>
		<cfset contactError = "Invalid request. Please try again.">
	<cfelse>
		<cfset local.name = request.sanitize.plain(form.contact_name, 80)>
		<cfset local.emailAddr = request.sanitize.email(form.contact_email)>
		<cfif local.loggedIn>
			<cfset local.message = request.sanitize.safeHtml(form.contact_message, 4000)>
		<cfelse>
			<cfset local.message = request.sanitize.plain(form.contact_message, 4000)>
		</cfif>
		<cfif NOT len(local.name) OR NOT len(local.emailAddr) OR NOT len(local.message)>
			<cfset contactError = "Please enter a valid name, email, and message.">
		<cfelse>
			<cf_email to="#request.emailOwner#" from="#request.w#" replyto="#local.emailAddr#" subject="Contact form: #encodeForHtml(left(local.name, 50))#" template="contact" contactName="#local.name#" contactEmail="#local.emailAddr#" contactMessage="#local.message#" siteName="Video Hub" siteUrl="#request.absoluteURL#" donotsend="false">
			<cfset contactSent = structKeyExists(caller, "emailSent") AND caller.emailSent>
			<cfif contactSent>
				<cf_email to="#local.emailAddr#" from="#request.w#" subject="We received your message" template="contact_reply" contactName="#local.name#" siteName="Video Hub" siteUrl="#request.absoluteURL#" donotsend="false">
				<cflocation url="contact.cfm?sent=1" addtoken="false" statuscode="302">
			</cfif>
		</cfif>
	</cfif>
</cfif>
<cfif url.sent EQ 1><cfset contactSent = true></cfif>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="utf-8">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<cfinclude template="meta.cfm">
	<cfoutput>#request.assets.renderHead()#</cfoutput>
</head>
<body class="d-flex flex-column min-vh-100">
	<cfinclude template="header.cfm">
	<main class="container flex-grow-1 py-5">
		<div class="row justify-content-center">
			<div class="col-lg-6">
				<h1 class="mb-3">Contact us</h1>
				<cfif contactSent>
					<div class="alert alert-success">Thank you. Your message has been sent. We'll get back to you soon. You will also receive a confirmation email.</div>
					<p><a href="index.cfm" class="btn btn-outline-primary">Back to home</a></p>
				<cfelse>
					<p class="text-muted mb-4">Send us a message and we'll respond as soon as we can.</p>
					<cfif len(contactError)><div class="alert alert-danger"><cfoutput>#encodeForHtml(contactError)#</cfoutput></div></cfif>
					<cfoutput>
					<form method="post" action="contact.cfm" class="needs-validation" novalidate>
						<cfinclude template="includes/_csrf.cfm">
						<input type="hidden" name="submit" value="Send">
						<div class="mb-3">
							<label for="contact_name" class="form-label">Name</label>
							<input type="text" class="form-control" name="contact_name" id="contact_name" value="#encodeForHtmlAttribute(form.contact_name)#" maxlength="80" required>
							<div class="invalid-feedback">Enter your name.</div>
						</div>
						<div class="mb-3">
							<label for="contact_email" class="form-label">Email</label>
							<input type="email" class="form-control" name="contact_email" id="contact_email" value="#encodeForHtmlAttribute(form.contact_email)#" maxlength="190" required>
							<div class="invalid-feedback">Enter a valid email.</div>
						</div>
						<div class="mb-3 vs-field-wrap">
							<label for="contact_message" class="form-label">Message</label>
							<cfif local.loggedIn><cfinclude template="includes/_editor_toggle.cfm"></cfif>
							<textarea class="form-control <cfif local.loggedIn>vs-rich-text</cfif>" name="contact_message" id="contact_message" rows="5" maxlength="4000" data-count="1" data-maxlength="4000" data-maxwords="600" required>#encodeForHtml(form.contact_message)#</textarea>
							<div class="vs-char-count" aria-live="polite"></div>
							<div class="invalid-feedback">Enter a message.</div>
						</div>
						<button type="submit" class="btn btn-primary">Send</button>
						<a href="index.cfm" class="btn btn-outline-secondary ms-2">Cancel</a>
					</form>
					</cfoutput>
				</cfif>
			</div>
		</div>
	</main>
	<cfinclude template="footer.cfm">
</body>
</html>
