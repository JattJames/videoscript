<cfparam name="adminTitle" default="Admin">
<cfparam name="adminLead" default="">
<cfparam name="adminNav" default="home">
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="utf-8">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<title><cfoutput>#encodeForHtml(adminTitle)#</cfoutput></title>
	<cfoutput>#request.assets.renderHead()#</cfoutput>
</head>
<body class="vs-admin">
	<div class="vs-admin-shell">
		<aside class="vs-admin-sidebar">
			<div class="vs-admin-brand">
				<cfoutput><a href="#request.absoluteURL#admin/" class="vs-admin-brand-link">Video Hub</a></cfoutput>
				<span class="vs-admin-brand-kicker">Admin</span>
			</div>
			<nav class="vs-admin-nav" aria-label="Admin">
				<a href="index.cfm" class="vs-admin-nav-link<cfif adminNav EQ 'home'> is-active</cfif>">Dashboard</a>
				<a href="video-api.cfm" class="vs-admin-nav-link<cfif adminNav EQ 'api'> is-active</cfif>">Video API</a>
				<a href="users.cfm" class="vs-admin-nav-link<cfif adminNav EQ 'users'> is-active</cfif>">Users</a>
				<a href="languages.cfm" class="vs-admin-nav-link<cfif adminNav EQ 'languages'> is-active</cfif>">Languages</a>
			</nav>
			<div class="vs-admin-sidebar-foot">
				<cfoutput>
					<div class="vs-admin-user">#encodeForHtml(session.user.display_name)#</div>
					<a href="#request.absoluteURL#" class="vs-admin-nav-link">Back to site</a>
					<a href="#request.absoluteURL#auth/logout.cfm" class="vs-admin-nav-link">Logout</a>
				</cfoutput>
			</div>
		</aside>
		<div class="vs-admin-main">
			<header class="vs-admin-hero">
				<div class="vs-admin-hero-inner">
					<div>
						<p class="vs-admin-kicker mb-1">Administration</p>
						<h1><cfoutput>#encodeForHtml(adminTitle)#</cfoutput></h1>
						<cfif len(adminLead)><p class="lead mb-0"><cfoutput>#encodeForHtml(adminLead)#</cfoutput></p></cfif>
					</div>
					<button type="button" class="btn btn-outline-light btn-sm vs-theme-toggle" aria-label="Toggle light/dark theme"><span class="vs-theme-icon">&#9728;</span></button>
				</div>
			</header>
			<main class="vs-admin-content">
