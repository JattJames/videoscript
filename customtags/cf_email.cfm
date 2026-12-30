<cfsetting enablecfoutputonly="true">
<!---
  Custom tag: cf_email
  Sends HTML email using built-in templates. CSS from css/email.css (inlined).
  Attributes: to, from, subject, type="html", donotsend="false", template,
    cc, bcc, replyto, failto,
    template-specific: videoTitle, videoUrl, videoThumbUrl, senderName, siteName, siteUrl,
    resetLink, userName, body, contactName, contactEmail, contactMessage, welcomeDisplayName
  Usage: <cf_email to="..." subject="..." template="video_share" videoTitle="..." videoUrl="..." />
--->
<cfparam name="attributes.to" default="">
<cfparam name="attributes.from" default="#(structKeyExists(request, 'w') ? request.w : 'noreply@example.com')#">
<cfparam name="attributes.subject" default="">
<cfparam name="attributes.type" default="html">
<cfparam name="attributes.donotsend" default="false">
<cfparam name="attributes.template" default="generic">
<cfparam name="attributes.cc" default="">
<cfparam name="attributes.bcc" default="">
<cfparam name="attributes.replyto" default="">
<cfparam name="attributes.failto" default="#(structKeyExists(request, 'Mfailto') ? request.Mfailto : '')#">
<cfparam name="attributes.videoTitle" default="">
<cfparam name="attributes.videoUrl" default="">
<cfparam name="attributes.videoThumbUrl" default="">
<cfparam name="attributes.senderName" default="A friend">
<cfparam name="attributes.siteName" default="Video Hub">
<cfparam name="attributes.siteUrl" default="#(structKeyExists(request, 'absoluteURL') ? request.absoluteURL : '')#">
<cfparam name="attributes.resetLink" default="">
<cfparam name="attributes.userName" default="">
<cfparam name="attributes.body" default="">
<cfparam name="attributes.contactName" default="">
<cfparam name="attributes.contactEmail" default="">
<cfparam name="attributes.contactMessage" default="">
<cfparam name="attributes.welcomeDisplayName" default="">
<cfif NOT len(trim(attributes.from)) AND structKeyExists(request, "w")><cfset attributes.from = request.w></cfif>
<cfif NOT len(trim(attributes.siteUrl)) AND structKeyExists(request, "absoluteURL")><cfset attributes.siteUrl = request.absoluteURL></cfif>

<cfset var doSend = NOT (yesNoFormat(attributes.donotsend))>
<cfset var html = "">
<cfset var cssContent = "">
<cfset var cssPath = getDirectoryFromPath(getCurrentTemplatePath()) & "../css/email.css">
<cfif fileExists(cssPath)>
	<cftry>
		<cffile action="read" file="#cssPath#" variable="cssContent">
		<cfcatch><cfset cssContent = ""></cfcatch>
	</cftry>
</cfif>

<cfset html = "<!DOCTYPE html><html><head><meta charset=""utf-8""><meta name=""viewport"" content=""width=device-width,initial-scale=1""><style type=""text/css"">" & cssContent & "</style></head><body class=""vs-email-body"">">
<cfset html = html & "<div class=""vs-email-wrap""><div class=""vs-email-header""><h1>" & encodeForHtml(attributes.siteName) & "</h1><p>"></cfset>

<cfswitch expression="#lcase(trim(attributes.template))#">
	<cfcase value="video_share">
		<cfset html = html & "A video was shared with you</p></div><div class=""vs-email-main"">">
		<cfset html = html & "<p class=""vs-email-text"">" & encodeForHtml(attributes.senderName) & " thought you might like this video.</p>">
		<cfset html = html & "<div class=""vs-email-video-card""><a href=""#encodeForHtmlAttribute(attributes.videoUrl)#"">">
		<cfif len(trim(attributes.videoThumbUrl))>
			<cfset html = html & "<img src=""#encodeForHtmlAttribute(attributes.videoThumbUrl)#"" alt="""" class=""vs-email-video-thumb"" width=""560"" height=""315"" />">
		</cfif>
		<cfset html = html & "<div class=""vs-email-video-body""><p class=""vs-email-video-title"">" & encodeForHtml(attributes.videoTitle) & "</p><span class=""vs-email-btn"">Watch video</span></div></a></div>">
	</cfcase>
	<cfcase value="welcome">
		<cfset html = html & "Welcome to " & encodeForHtml(attributes.siteName) & "</p></div><div class=""vs-email-main"">">
		<cfset html = html & "<p class=""vs-email-text"">Hi" & (len(trim(attributes.welcomeDisplayName)) ? " " & encodeForHtml(attributes.welcomeDisplayName) : "") & ",</p>">
		<cfset html = html & "<p class=""vs-email-text"">Your account has been created. You can sign in and start saving playlists and preferences.</p>">
		<cfset html = html & "<p class=""vs-email-text""><a href=""#encodeForHtmlAttribute(attributes.siteUrl & 'auth/login.cfm')#"" class=""vs-email-btn"">Sign in</a></p>">
	</cfcase>
	<cfcase value="forgot_password">
		<cfset html = html & "Reset your password</p></div><div class=""vs-email-main"">">
		<cfset html = html & "<p class=""vs-email-text"">We received a request to reset the password for your account.</p>">
		<cfset html = html & "<p class=""vs-email-text"">Click the button below to choose a new password. This link expires in 1 hour.</p>">
		<cfset html = html & "<p class=""vs-email-text""><a href=""#encodeForHtmlAttribute(attributes.resetLink)#"" class=""vs-email-btn"">Reset password</a></p>">
		<cfset html = html & "<p class=""vs-email-text"" style=""font-size:13px;color:##71717a;"">If you didn't request this, you can ignore this email.</p>">
	</cfcase>
	<cfcase value="password_reset">
		<cfset html = html & "Password updated</p></div><div class=""vs-email-main"">">
		<cfset html = html & "<p class=""vs-email-text"">Hi" & (len(trim(attributes.userName)) ? " " & encodeForHtml(attributes.userName) : "") & ",</p>">
		<cfset html = html & "<p class=""vs-email-text"">Your password has been changed successfully. If you did not make this change, please contact support.</p>">
		<cfset html = html & "<p class=""vs-email-text""><a href=""#encodeForHtmlAttribute(attributes.siteUrl & 'auth/login.cfm')#"" class=""vs-email-btn"">Sign in</a></p>">
	</cfcase>
	<cfcase value="contact">
		<cfset html = html & "Contact form submission</p></div><div class=""vs-email-main"">">
		<cfset html = html & "<p class=""vs-email-text""><strong>From:</strong> " & encodeForHtml(attributes.contactName) & " &lt;" & encodeForHtml(attributes.contactEmail) & "&gt;</p>">
		<cfset html = html & "<div class=""vs-email-highlight"">" & encodeForHtml(attributes.contactMessage) & "</div>">
	</cfcase>
	<cfcase value="contact_reply">
		<cfset html = html & "We received your message</p></div><div class=""vs-email-main"">">
		<cfset html = html & "<p class=""vs-email-text"">Hi " & encodeForHtml(attributes.contactName) & ",</p>">
		<cfset html = html & "<p class=""vs-email-text"">Thank you for contacting " & encodeForHtml(attributes.siteName) & ". We have received your message and will get back to you soon.</p>">
	</cfcase>
	<cfdefaultcase>
		<cfset html = html & "</p></div><div class=""vs-email-main"">">
		<cfif len(trim(attributes.body))>
			<cfset html = html & "<div class=""vs-email-text"">" & attributes.body & "</div>">
		</cfif>
	</cfdefaultcase>
</cfswitch>

<cfset html = html & "<div class=""vs-email-divider""></div><div class=""vs-email-footer"">" & encodeForHtml(attributes.siteName) & " &middot; <a href=""#encodeForHtmlAttribute(attributes.siteUrl)#"">" & encodeForHtml(attributes.siteUrl) & "</a></div></div></body></html>">

<cfif doSend AND len(trim(attributes.to)) AND len(trim(attributes.subject))>
	<cfif structKeyExists(request, "MailServer") AND len(trim(request.MailServer))>
		<cftry>
			<cfmail to="#trim(attributes.to)#" from="#trim(attributes.from)#" subject="#trim(attributes.subject)#" type="#attributes.type#" server="#request.MailServer#" username="#request.MailUser#" password="#request.Mailpass#" port="#request.MPort#">
				<cfif len(trim(attributes.failto))><cfmailparam name="failto" value="#trim(attributes.failto)#"></cfif>
				<cfif len(trim(attributes.replyto))><cfmailparam name="replyto" value="#trim(attributes.replyto)#"></cfif>
				<cfif len(trim(attributes.cc))><cfmailparam name="cc" value="#trim(attributes.cc)#"></cfif>
				<cfif len(trim(attributes.bcc))><cfmailparam name="bcc" value="#trim(attributes.bcc)#"></cfif>
				#html#
			</cfmail>
			<cfset caller.emailSent = true>
			<cfcatch>
				<cfset caller.emailSent = false>
				<cfset caller.emailError = cfcatch.message>
			</cfcatch>
		</cftry>
	<cfelse>
		<cfset caller.emailSent = false>
		<cfset caller.emailError = "Mail server not configured">
	</cfif>
<cfelse>
	<cfset caller.emailSent = false>
	<cfif yesNoFormat(attributes.donotsend)><cfset caller.emailSkipped = true></cfif>
</cfif>

<cfsetting enablecfoutputonly="false">
