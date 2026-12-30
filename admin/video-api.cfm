<cfsetting enablecfoutputonly="false">
<cfprocessingdirective pageencoding="utf-8">
<cfif NOT request.isAdmin>
	<cflocation url="#request.absoluteURL#auth/login.cfm" addtoken="false" statuscode="302">
</cfif>
<cfparam name="url.saved" default="">
<cfparam name="form.save" default="">
<cfparam name="form.video_source" default="youtube">
<cfparam name="form.youtubeAPI" default="">
<cfparam name="form.vimeoAPI" default="">
<cfparam name="form.dailymotionAPI" default="">
<cfparam name="form.youtubeQuotaDaily" default="10000">
<cfparam name="form.api_label" default="">
<cfset pageTitle = "Video API Settings">
<cfset request.assets.addBootstrapFamms()>
<cfset saveError = "">
<cfset settings = application.videoApi.getSettings()>
<cfset youtubeField = settings.youtubeAPI>
<cfif youtubeField EQ "0" OR youtubeField EQ "put your dummy key -- here">
	<cfset youtubeField = "">
</cfif>

<cfif form.save EQ "Save">
	<cfif NOT request.sanitize.validateCsrf()>
		<cfset saveError = "Invalid request. Please try again.">
	<cfelse>
		<cfset local.source = lcase(request.sanitize.plain(form.video_source, 20))>
		<cfset local.youtube = request.sanitize.plain(form.youtubeAPI, 255)>
		<cfset local.vimeo = request.sanitize.plain(form.vimeoAPI, 255)>
		<cfset local.dm = request.sanitize.plain(form.dailymotionAPI, 255)>
		<cfset local.quota = val(form.youtubeQuotaDaily)>
		<cfset local.label = request.sanitize.plain(form.api_label, 100)>
		<cfif NOT listFindNoCase("youtube,vimeo,dailymotion", local.source)>
			<cfset saveError = "Choose one video source.">
		<cfelseif local.source EQ "youtube" AND (NOT len(local.youtube) OR local.youtube EQ "0" OR local.youtube EQ "put your dummy key -- here")>
			<cfset saveError = "Enter a YouTube API key for the active source.">
		<cfelseif local.source EQ "vimeo" AND NOT len(local.vimeo)>
			<cfset saveError = "Enter a Vimeo access token for the active source.">
		<cfelse>
			<cftry>
				<cfset application.videoApi.saveSettings(local.source, local.youtube, local.vimeo, local.dm, local.quota, local.label)>
				<cfset application.videoSettings = application.videoApi.getSettings()>
				<cfset structDelete(application, "yt")>
				<cfcatch>
					<cfset saveError = "Could not save settings.">
				</cfcatch>
			</cftry>
			<cfif NOT len(saveError)>
				<cflocation url="video-api.cfm?saved=1" addtoken="false">
			</cfif>
		</cfif>
	</cfif>
	<cfset settings = application.videoApi.getSettings()>
	<cfset youtubeField = settings.youtubeAPI>
	<cfif youtubeField EQ "0" OR youtubeField EQ "put your dummy key -- here">
		<cfset youtubeField = "">
	</cfif>
</cfif>
<cfset adminTitle = pageTitle>
<cfset adminLead = "Only one video site can be active. Other keys stay stored but unused.">
<cfset adminNav = "api">
<cfinclude template="../includes/_admin_start.cfm">
<cfoutput>
		<cfif url.saved EQ "1">
			<div class="alert alert-success">Settings saved. The site now uses #encodeForHtml(application.videoApi.sourceLabel())# only.</div>
		</cfif>
		<cfif len(saveError)>
			<div class="alert alert-danger">#encodeForHtml(saveError)#</div>
		</cfif>

		<div class="card vs-admin-card shadow-sm mb-4">
			<div class="card-header vs-card-header">Active source: #encodeForHtml(application.videoApi.sourceLabel(settings.source))#</div>
			<div class="card-body">
				<form method="post" action="video-api.cfm" class="needs-validation" novalidate>
					<cfinclude template="../includes/_csrf.cfm">
					<input type="hidden" name="save" value="Save">
					<div class="mb-3">
						<label for="video_source" class="form-label">Video site</label>
						<select class="form-select" name="video_source" id="video_source" required>
							<option value="youtube" <cfif settings.source EQ "youtube">selected</cfif>>YouTube</option>
							<option value="vimeo" <cfif settings.source EQ "vimeo">selected</cfif>>Vimeo</option>
							<option value="dailymotion" <cfif settings.source EQ "dailymotion">selected</cfif>>Dailymotion</option>
						</select>
						<div class="invalid-feedback">Choose one video site.</div>
					</div>
					<div class="mb-3">
						<label for="api_label" class="form-label">Label</label>
						<input type="text" class="form-control" name="api_label" id="api_label" value="#encodeForHtmlAttribute(settings.label)#" maxlength="100">
					</div>
					<div class="mb-3">
						<label for="youtubeAPI" class="form-label">YouTube API key</label>
						<input type="text" class="form-control font-monospace" name="youtubeAPI" id="youtubeAPI" value="#encodeForHtmlAttribute(youtubeField)#" maxlength="255" autocomplete="off" placeholder="put your dummy key -- here">
					</div>
					<div class="mb-3">
						<label for="youtubeQuotaDaily" class="form-label">YouTube daily request limit</label>
						<input type="number" class="form-control" name="youtubeQuotaDaily" id="youtubeQuotaDaily" value="#val(settings.quota)#" min="0" max="1000000">
					</div>
					<div class="mb-3">
						<label for="vimeoAPI" class="form-label">Vimeo access token</label>
						<input type="text" class="form-control font-monospace" name="vimeoAPI" id="vimeoAPI" value="#encodeForHtmlAttribute(settings.vimeoAPI)#" maxlength="255" autocomplete="off">
					</div>
					<div class="mb-3">
						<label for="dailymotionAPI" class="form-label">Dailymotion API key (optional)</label>
						<input type="text" class="form-control font-monospace" name="dailymotionAPI" id="dailymotionAPI" value="#encodeForHtmlAttribute(settings.dailymotionAPI)#" maxlength="255" autocomplete="off">
						<div class="form-text">Dailymotion public video search works without a key. A key is stored for future use.</div>
					</div>
					<button type="submit" class="btn btn-primary">Save and activate this source</button>
				</form>
			</div>
		</div>

</cfoutput>
<cfinclude template="../includes/_admin_end.cfm">
