<cfsetting enablecfoutputonly="false">
<cfif NOT request.isAdmin>
	<cflocation url="#request.absoluteURL#auth/login.cfm" addtoken="false" statuscode="302">
</cfif>

<cfparam name="form.add_lang" default="">
<cfparam name="form.add_key" default="">
<cfparam name="form.code" default="">
<cfparam name="form.name" default="">
<cfparam name="form.key_name" default="">
<cfparam name="form.key_value" default="">
<cfparam name="url.lang" default="">
<cfset langError = "">
<cfset request.assets.addBootstrapFamms()>

<cftry>
	<cfset languages = request.i18n.getLanguages(false)>
	<cfcatch>
		<cfset languages = queryNew("id,code,name,is_default")>
		<cfset request.dbError = "Run the database migration first.">
	</cfcatch>
</cftry>

<cfif cgi.request_method EQ "POST">
	<cfif NOT request.sanitize.validateCsrf()>
		<cfset langError = "Invalid request. Please try again.">
	<cfelse>
		<cfif form.add_lang EQ "Add">
			<cfset local.code = request.sanitize.plain(form.code, 10)>
			<cfset local.name = request.sanitize.plain(form.name, 80)>
			<cfif len(local.code) AND len(local.name)>
				<cftry>
					<cfset request.i18n.addLanguage(local.code, local.name)>
					<cflocation url="languages.cfm" addtoken="false" statuscode="302">
					<cfcatch><cfset langError = "Could not add language."></cfcatch>
				</cftry>
			<cfelse>
				<cfset langError = "Enter a language code and name.">
			</cfif>
		</cfif>
		<cfif form.add_key EQ "Save" AND val(url.lang) GT 0>
			<cfset local.keyName = request.sanitize.plain(form.key_name, 120)>
			<cfset local.keyValue = request.sanitize.safeHtml(form.key_value, 2000)>
			<cfif len(local.keyName)>
				<cfset request.i18n.setTranslation(val(url.lang), local.keyName, local.keyValue)>
				<cflocation url="languages.cfm?lang=#val(url.lang)#" addtoken="false" statuscode="302">
			</cfif>
		</cfif>
	</cfif>
</cfif>

<cfset translations = queryNew("id,key_name,value")>
<cfif val(url.lang) GT 0>
	<cftry>
		<cfset translations = request.i18n.getAllTranslations(val(url.lang))>
		<cfcatch>
			<cfset translations = queryNew("id,key_name,value")>
			<cfset request.dbError = "Run the database migration first.">
		</cfcatch>
	</cftry>
</cfif>
<cfset adminTitle = "Languages & translations">
<cfset adminLead = "Add languages and translatable strings.">
<cfset adminNav = "languages">
<cfinclude template="../includes/_admin_start.cfm">
		<cfif len(langError)><div class="alert alert-danger"><cfoutput>#encodeForHtml(langError)#</cfoutput></div></cfif>
		<cfif isDefined("request.dbError")>
			<div class="alert alert-warning"><cfoutput>#encodeForHtml(request.dbError)#</cfoutput></div>
		<cfelse>
			<div class="card shadow-sm mb-4">
				<div class="card-header vs-card-header">Add language</div>
				<div class="card-body">
					<form method="post" action="languages.cfm" class="row g-2 align-items-end needs-validation" novalidate>
						<cfinclude template="../includes/_csrf.cfm">
						<input type="hidden" name="add_lang" value="Add">
						<div class="col-auto"><label class="form-label small mb-0">Code</label><input type="text" class="form-control form-control-sm" name="code" maxlength="10" required><div class="invalid-feedback">Required.</div></div>
						<div class="col-auto"><label class="form-label small mb-0">Name</label><input type="text" class="form-control form-control-sm" name="name" maxlength="80" required><div class="invalid-feedback">Required.</div></div>
						<div class="col-auto"><button type="submit" class="btn btn-primary btn-sm">Add language</button></div>
					</form>
				</div>
			</div>
			<div class="row">
				<div class="col-md-4">
					<div class="card shadow-sm mb-4">
						<div class="card-header vs-card-header">Languages</div>
						<ul class="list-group list-group-flush">
							<cfoutput query="languages">
								<li class="list-group-item d-flex justify-content-between <cfif val(url.lang) EQ id>active</cfif>">
									<a href="languages.cfm?lang=#id#" class="text-decoration-none">#encodeForHtml(name)# (#encodeForHtml(code)#)</a>
									<cfif is_default EQ 1><span class="badge bg-primary">default</span></cfif>
								</li>
							</cfoutput>
						</ul>
					</div>
				</div>
				<div class="col-md-8">
					<cfif val(url.lang) GT 0>
						<div class="card shadow-sm mb-4">
							<div class="card-header vs-card-header">Add / edit translation</div>
							<div class="card-body">
								<cfoutput>
								<form method="post" action="languages.cfm?lang=#val(url.lang)#" class="needs-validation" novalidate>
									<cfinclude template="../includes/_csrf.cfm">
									<input type="hidden" name="add_key" value="Save">
									<div class="mb-2"><input type="text" class="form-control form-control-sm" name="key_name" placeholder="e.g. nav.home" maxlength="120" required><div class="invalid-feedback">Key required.</div></div>
									<div class="mb-2 vs-field-wrap">
										<cfinclude template="../includes/_editor_toggle.cfm">
										<textarea class="form-control vs-rich-text" name="key_value" rows="3" maxlength="2000" data-count="1" data-maxlength="2000" data-maxwords="300" placeholder="Translated value"></textarea>
										<div class="vs-char-count" aria-live="polite"></div>
									</div>
									<button type="submit" class="btn btn-primary btn-sm">Save</button>
								</form>
								</cfoutput>
							</div>
							<div class="table-responsive">
								<table class="table table-sm mb-0">
									<thead><tr><th>Key</th><th>Value</th></tr></thead>
									<tbody>
										<cfoutput query="translations">
											<tr><td>#encodeForHtml(key_name)#</td><td>#encodeForHtml(value)#</td></tr>
										</cfoutput>
									</tbody>
								</table>
							</div>
						</div>
					<cfelse>
						<p class="text-muted">Select a language to manage its translations.</p>
					</cfif>
				</div>
			</div>
		</cfif>
<cfinclude template="../includes/_admin_end.cfm">
