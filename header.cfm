<cfparam name="url.action" default="">
<cfinvoke component="#request.cfcPath#.video" method="getHeaders" status="1" returnvariable="showheader"/>
<cfoutput>
  <nav class="navbar navbar-expand-lg vs-navbar">
  <div class="container">
    <a class="navbar-brand" href="#request.absoluteURL#index.cfm">
      <cfloop query="showheader"><cfif len(trim(header))>#encodeForHtml(header)#<cfelse>Video Hub</cfif></cfloop>
      <cfif NOT showheader.recordCount>Video Hub</cfif>
    </a>
    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="##vsNavbar" aria-controls="vsNavbar" aria-expanded="false" aria-label="Toggle navigation">
      <span class="navbar-toggler-icon"></span>
    </button>
    <div class="collapse navbar-collapse" id="vsNavbar">
      <ul class="navbar-nav me-auto mb-2 mb-lg-0">
        <li class="nav-item"><a class="nav-link <cfif NOT isDefined('url.action') OR url.action EQ ''>active</cfif>" href="#request.absoluteURL#index.cfm">Home</a></li>
        <li class="nav-item"><a class="nav-link <cfif url.action EQ 'toprecentfeatured'>active</cfif>" href="#request.absoluteURL#videos.cfm?action=toprecentfeatured">Featured</a></li>
        <li class="nav-item"><a class="nav-link <cfif url.action EQ 'topviewed'>active</cfif>" href="#request.absoluteURL#videos.cfm?action=topviewed">Top Viewed</a></li>
        <li class="nav-item"><a class="nav-link <cfif url.action EQ 'toprecent'>active</cfif>" href="#request.absoluteURL#videos.cfm?action=toprecent">Recent</a></li>
        <li class="nav-item"><a class="nav-link <cfif url.action EQ 'toprated'>active</cfif>" href="#request.absoluteURL#videos.cfm?action=toprated">Top Rated</a></li>
        <li class="nav-item dropdown">
          <a class="nav-link dropdown-toggle" href="##" data-bs-toggle="dropdown" aria-expanded="false">More</a>
          <ul class="dropdown-menu">
            <li><a class="dropdown-item" href="#request.absoluteURL#videos.cfm?action=topdiscussed">Most Discussed</a></li>
            <li><a class="dropdown-item" href="#request.absoluteURL#videos.cfm?action=toplinked">Most Linked</a></li>
            <li><a class="dropdown-item" href="#request.absoluteURL#videos.cfm?action=toprespond">Most Responded</a></li>
            <li><a class="dropdown-item" href="#request.absoluteURL#videos.cfm?action=topfavs">Top Favorites</a></li>
            <li><a class="dropdown-item" href="#request.absoluteURL#videos.cfm?action=mobiles">Mobile Videos</a></li>
          </ul>
        </li>
        <cfif request.isLoggedIn>
        <cfif request.isAdmin><li class="nav-item"><a class="nav-link" href="#request.absoluteURL#admin/">Admin</a></li></cfif>
        <li class="nav-item dropdown">
          <a class="nav-link dropdown-toggle" href="##" data-bs-toggle="dropdown" aria-expanded="false">#encodeForHtml(session.user.display_name)#</a>
          <ul class="dropdown-menu dropdown-menu-end">
            <li><a class="dropdown-item" href="#request.absoluteURL#user/profile.cfm">Profile</a></li>
            <li><a class="dropdown-item" href="#request.absoluteURL#user/playlists.cfm">My playlists</a></li>
            <li><hr class="dropdown-divider"></li>
            <li><a class="dropdown-item" href="#request.absoluteURL#auth/logout.cfm">Logout</a></li>
          </ul>
        </li>
        <cfelse>
        <li class="nav-item"><a class="nav-link" href="#request.absoluteURL#auth/login.cfm">Login</a></li>
        <li class="nav-item"><a class="nav-link" href="#request.absoluteURL#auth/register.cfm">Register</a></li>
        </cfif>
      </ul>
      <div class="d-flex align-items-center gap-2 flex-wrap">
        <button type="button" class="btn btn-outline-secondary btn-sm vs-theme-toggle" aria-label="Toggle light/dark theme" title="Toggle light/dark theme" aria-pressed="false"><span class="vs-theme-icon">&##9728;</span></button>
        <form class="d-flex vs-search-form needs-validation" method="get" action="#request.absoluteURL#results.cfm" role="search" novalidate>
          <input class="form-control me-0 vs-search-input" type="search" name="searchvideos" placeholder="Search videos..." aria-label="Search" maxlength="255" required>
          <div class="invalid-feedback">Enter a search term.</div>
          <button class="btn btn-outline-primary" type="submit">Search</button>
        </form>
      </div>
    </div>
  </div>
</nav>
</cfoutput>
