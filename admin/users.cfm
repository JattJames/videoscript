<cfsetting enablecfoutputonly="false">
<cfif NOT request.isAdmin>
	<cflocation url="#request.absoluteURL#auth/login.cfm" addtoken="false" statuscode="302">
</cfif>

<cfparam name="form.create_user" default="">
<cfparam name="form.admin_action" default="">
<cfparam name="form.user_id" default="0">
<cfparam name="form.email" default="">
<cfparam name="form.password" default="">
<cfparam name="form.display_name" default="">
<cfparam name="form.role" default="user">
<cfset request.assets.addBootstrapFamms()>
<cfset usersError = "">

<cfif cgi.request_method EQ "POST">
	<cfif NOT request.sanitize.validateCsrf()>
		<cfset usersError = "Invalid request. Please try again.">
	<cfelse>
		<cfset local.uid = val(form.user_id)>
		<cfif form.admin_action EQ "unlock" AND local.uid GT 0>
			<cfset request.userService.unlockUser(local.uid)>
			<cflocation url="users.cfm" addtoken="false" statuscode="302">
		</cfif>
		<cfif form.admin_action EQ "suspend" AND local.uid GT 0>
			<cfset request.userService.updateUserStatus(local.uid, "suspended")>
			<cflocation url="users.cfm" addtoken="false" statuscode="302">
		</cfif>
		<cfif form.admin_action EQ "activate" AND local.uid GT 0>
			<cfset request.userService.updateUserStatus(local.uid, "active")>
			<cflocation url="users.cfm" addtoken="false" statuscode="302">
		</cfif>
		<cfif form.admin_action EQ "reset_views" AND local.uid GT 0>
			<cfset request.userService.resetVideoViews(local.uid)>
			<cflocation url="users.cfm?reset=1" addtoken="false" statuscode="302">
		</cfif>
		<cfif form.admin_action EQ "reset_views_all">
			<cfset request.userService.resetVideoViews()>
			<cflocation url="users.cfm?reset=all" addtoken="false" statuscode="302">
		</cfif>
		<cfif form.admin_action EQ "delete" AND local.uid GT 0 AND local.uid NEQ session.user.id>
			<cfset request.userService.deleteUser(local.uid)>
			<cflocation url="users.cfm" addtoken="false" statuscode="302">
		</cfif>
		<cfif form.create_user EQ "Create">
			<cfset local.emailAddr = request.sanitize.email(form.email)>
			<cfset local.display = request.sanitize.plain(form.display_name, 80)>
			<cfset local.role = listFindNoCase("user,admin", form.role) ? lcase(form.role) : "user">
			<cfif len(local.emailAddr) AND len(form.password) GTE 6>
				<cfset regResult = request.userService.register(local.emailAddr, form.password, local.display)>
				<cfif regResult.success>
					<cfset request.userService.updateUserStatus(regResult.user.id, "active", local.role)>
				</cfif>
				<cflocation url="users.cfm?created=1" addtoken="false" statuscode="302">
			<cfelse>
				<cfset usersError = "Enter a valid email and a password of at least 6 characters.">
			</cfif>
		</cfif>
	</cfif>
</cfif>

<cftry>
	<cfset users = request.userService.listUsers()>
	<cfcatch>
		<cfset users = queryNew("id,email,display_name,role,valid,isaccountlogged", "integer,varchar,varchar,varchar,integer,varchar")>
		<cfset request.dbError = "Could not load users.">
	</cfcatch>
</cftry>
<cfset adminTitle = "Users & managers">
<cfset adminLead = "Create, suspend, or delete users; reset video views.">
<cfset adminNav = "users">
<cfinclude template="../includes/_admin_start.cfm">
		<cfif len(usersError)><div class="alert alert-danger"><cfoutput>#encodeForHtml(usersError)#</cfoutput></div></cfif>
		<cfif isDefined("request.dbError")>
			<div class="alert alert-warning">Could not load users. Run the database migration first.</div>
		<cfelse>
			<cfif isDefined("url.created") AND url.created EQ "1">
				<div class="alert alert-success">User created.</div>
			</cfif>
			<cfif isDefined("url.reset")>
				<div class="alert alert-success">Video views reset.</div>
			</cfif>

			<div class="card vs-admin-card shadow-sm mb-4">
				<div class="card-header vs-card-header">Create user</div>
				<div class="card-body">
					<form method="post" action="users.cfm" class="row g-2 align-items-end needs-validation" novalidate>
						<cfinclude template="../includes/_csrf.cfm">
						<input type="hidden" name="create_user" value="Create">
						<div class="col-md-2"><label class="form-label small mb-0">Email</label><input type="email" class="form-control form-control-sm" name="email" required maxlength="190"><div class="invalid-feedback">Valid email required.</div></div>
						<div class="col-md-2"><label class="form-label small mb-0">Password</label><input type="password" class="form-control form-control-sm" name="password" minlength="6" required><div class="invalid-feedback">Min 6 characters.</div></div>
						<div class="col-md-2"><label class="form-label small mb-0">Display name</label><input type="text" class="form-control form-control-sm" name="display_name" maxlength="80"></div>
						<div class="col-md-2"><label class="form-label small mb-0">Role</label><select class="form-select form-select-sm" name="role"><option value="user">User</option><option value="admin">Admin</option></select></div>
						<div class="col-md-2"><button type="submit" class="btn btn-primary btn-sm">Create user</button></div>
					</form>
				</div>
			</div>

			<div class="card vs-admin-card shadow-sm mb-4">
				<div class="card-header vs-card-header d-flex justify-content-between align-items-center">
					<span>All users</span>
					<form method="post" action="users.cfm" data-confirm="Reset view counts for ALL users?">
						<cfinclude template="../includes/_csrf.cfm">
						<input type="hidden" name="admin_action" value="reset_views_all">
						<button type="submit" class="btn btn-sm btn-outline-light">Reset all views</button>
					</form>
				</div>
				<div class="table-responsive">
					<table class="table table-hover table-striped mb-0">
						<thead>
							<tr>
								<th>ID</th>
								<th>Email</th>
								<th>Display name</th>
								<th>Role</th>
								<th>Status</th>
								<th>Actions</th>
							</tr>
						</thead>
						<tbody>
							<cfoutput query="users">
								<tr>
									<td>#id#</td>
									<td>#encodeForHtml(email)#</td>
									<td>#encodeForHtml(display_name)#</td>
									<td><span class="badge #role EQ 'admin' ? 'bg-danger' : 'bg-secondary'#">#encodeForHtml(role)#</span></td>
									<td><span class="badge #valid EQ 1 ? 'bg-success' : 'bg-warning'#">#valid EQ 1 ? 'active' : 'suspended'#</span><cfif structKeyExists(users, 'isaccountlogged') AND isaccountlogged EQ '1'> <span class="badge bg-danger">Locked</span></cfif></td>
									<td class="d-flex flex-wrap gap-1">
										<cfif structKeyExists(users, 'isaccountlogged') AND isaccountlogged EQ '1'>
											<form method="post" action="users.cfm"><input type="hidden" name="csrf_token" value="#encodeForHtmlAttribute(request.sanitize.getCsrfToken())#"><input type="hidden" name="admin_action" value="unlock"><input type="hidden" name="user_id" value="#id#"><button class="btn btn-sm btn-outline-info" type="submit">Unlock</button></form>
										</cfif>
										<cfif valid EQ 1>
											<form method="post" action="users.cfm"><input type="hidden" name="csrf_token" value="#encodeForHtmlAttribute(request.sanitize.getCsrfToken())#"><input type="hidden" name="admin_action" value="suspend"><input type="hidden" name="user_id" value="#id#"><button class="btn btn-sm btn-outline-warning" type="submit">Suspend</button></form>
										</cfif>
										<cfif valid NEQ 1>
											<form method="post" action="users.cfm"><input type="hidden" name="csrf_token" value="#encodeForHtmlAttribute(request.sanitize.getCsrfToken())#"><input type="hidden" name="admin_action" value="activate"><input type="hidden" name="user_id" value="#id#"><button class="btn btn-sm btn-outline-success" type="submit">Activate</button></form>
										</cfif>
										<form method="post" action="users.cfm"><input type="hidden" name="csrf_token" value="#encodeForHtmlAttribute(request.sanitize.getCsrfToken())#"><input type="hidden" name="admin_action" value="reset_views"><input type="hidden" name="user_id" value="#id#"><button class="btn btn-sm btn-outline-secondary" type="submit">Reset views</button></form>
										<cfif id NEQ session.user.id>
											<form method="post" action="users.cfm" data-confirm="Delete this user and their playlists?"><input type="hidden" name="csrf_token" value="#encodeForHtmlAttribute(request.sanitize.getCsrfToken())#"><input type="hidden" name="admin_action" value="delete"><input type="hidden" name="user_id" value="#id#"><button class="btn btn-sm btn-outline-danger" type="submit">Delete</button></form>
										</cfif>
									</td>
								</tr>
							</cfoutput>
						</tbody>
					</table>
				</div>
			</div>
		</cfif>

<cfinclude template="../includes/_admin_end.cfm">
