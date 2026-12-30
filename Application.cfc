<cfcomponent name="Application" displayname="Application Component for the Video">
<cfsetting requesttimeout="3000000">
<cfset this.name = "VideoManagement">
<cfset this.applicationTimeout = CreateTimeSpan(0,0,60,0)>
<cfset this.sessionManagement = "true">
<cfset this.sessionTimeout = CreateTimeSpan(0,0,30,0)>
<cfset this.clientManagement = "true">
<cfset this.customTagPaths = [getDirectoryFromPath(getCurrentTemplatePath()) & "customtags"]>
<cffunction name="onApplicationStart" returntype="boolean" output="true">
  <cfset Application.configured = 1>
  <cfset Application.datetimeConfigured = TimeFormat(Now(), "hh:mm tt") & "  " & DateFormat(Now(), "mm.dd.yyyy")>
  <cfset Application.currentSessions = 0>
  <cfset Application.dsn = "videos">
  <cfset Application.dbUser = "root">
  <cfset Application.dbPass = "">
  <cfset application.videoApi = createObject("component", "admin.com.VideoApi").init(dsn=Application.dsn, dbUser=Application.dbUser, dbPass=Application.dbPass)>
  <cfset application.videoApi.ensureSchema()>
  <cfset application.videoSettings = application.videoApi.getSettings()>
  <cfset application.youtubeApiKey = application.videoSettings.youtubeAPI>
  <cfset Application.yt = createObject("component", "admin.com.VideoSource").init(dsn=Application.dsn, dbUser=Application.dbUser, dbPass=Application.dbPass)>
  <cfset Application.themes = createObject("component", "admin.com.themes").getThemes()>
  <!--- Application Addresses --->
  <cfset setLocale("English (US)")>
  <!--- Set the session page encoding --->
  <cfset setencoding("URL", "utf-8")>
  <cfset setencoding("Form", "utf-8")>
  <cfcontent type="text/html; charset=utf-8">
  <cfreturn true>
</cffunction>
<cffunction name="onSessionStart" returntype="void">
</cffunction>
<cffunction name="onSessionEnd" returntype="void">
  <cfargument name="SessionScope" required="true">
  <cfargument name="ApplicationScope" required="true">
  <cflock name="lck_currentSessions" throwontimeout="Yes" timeout="7" type="EXCLUSIVE">
    <cfset sessionPosition = ListFind(ArrayToList(arguments.ApplicationScope.sessionData), arguments.SessionScope.sessionid)>
    <cfif sessionPosition neq 0>
      <cfset ArrayDeleteAt(arguments.ApplicationScope.sessionData, sessionPosition)>
      <cfset arguments.ApplicationScope.currentSessions = arguments.ApplicationScope.currentSessions - 1>
    </cfif>
  </cflock>
</cffunction>
<cffunction name="onRequestStart" returntype="boolean">
  <!--- Set up request variables here. --->
  <cfset request.dsn = "videos">
  <cfset request.user = "root">
  <cfset request.pass = "">
  <cfif (Not IsDefined("request.siteURL")) OR IsDefined("URL.flush")>
    <cflock scope="request" timeout="#CreateTimeSpan(0,0,20,0)#">
      <cfset request.SiteURL = replace(GetDirectoryFromPath("http://"&cgi.server_name&cgi.path_info),"\","")>
      <cfset request.file_path = GetDirectoryFromPath(GetCurrentTemplatePath())>
    </cflock>
  </cfif>
  <cfif structkeyexists(url,'reinit')>
    <cfset onApplicationStart()>
  </cfif>   
  <cfset request.absoluteDIR = reReplace(getDirectoryFromPath(getCurrentTemplatePath()), "[\\/]+$", "")>
  <cfset request.webRoot = replace(expandPath("/"), "\", "/", "all")>
  <cfset request.appPath = replace(request.absoluteDIR, "\", "/", "all")>
  <cfif right(request.webRoot, 1) NEQ "/">
    <cfset request.webRoot = request.webRoot & "/">
  </cfif>
  <cfif left(lcase(request.appPath), len(request.webRoot)) EQ lcase(request.webRoot)>
    <cfset request.absoluteURL = "/" & mid(request.appPath, len(request.webRoot) + 1, len(request.appPath))>
  <cfelse>
    <cfset request.absoluteURL = "/">
  </cfif>
  <cfif right(request.absoluteURL, 1) NEQ "/">
    <cfset request.absoluteURL = request.absoluteURL & "/">
  </cfif>
  <cfset request.basePath = "http://" & cgi.http_host & request.absoluteURL>
  <cfif cgi.https EQ "on" OR cgi.server_port_secure EQ 1>
    <cfset request.basePath = "https://" & cgi.http_host & request.absoluteURL>
  </cfif>
  <cfset request.cfcPath = "admin.com">
  <!--- jQuack-style asset manager: CSS/JS registered here, output via request.assets.renderHead() in layouts --->
  <cfset request.assets = createObject("component", "admin.com.Assets").init(baseURL=request.absoluteURL)>
  <cfset request.sanitize = createObject("component", "admin.com.Sanitize").init()>
  <cfset request.isLoggedIn = isDefined("session.user") AND structKeyExists(session.user, "id")>
  <cfset request.isAdmin = request.isLoggedIn AND structKeyExists(session.user, "role") AND (lcase(trim(session.user.role)) EQ "admin" OR trim(session.user.role) EQ "1")>
  <cfif NOT structKeyExists(application, "videoApi") OR NOT isObject(application.videoApi)>
    <cfset application.videoApi = createObject("component", "admin.com.VideoApi").init(dsn=request.dsn, dbUser=request.user, dbPass=request.pass)>
    <cfset application.videoApi.ensureSchema()>
  </cfif>
  <cfif NOT structKeyExists(application, "yt") OR NOT isObject(application.yt)>
    <cflock name="app_yt_init" type="exclusive" timeout="5">
      <cfif NOT structKeyExists(application, "yt") OR NOT isObject(application.yt)>
        <cfif NOT structKeyExists(application, "dsn") OR NOT len(application.dsn)>
          <cfset application.dsn = request.dsn>
          <cfset application.dbUser = request.user>
          <cfset application.dbPass = request.pass>
        </cfif>
        <cfset application.yt = createObject("component", "admin.com.VideoSource").init(dsn=application.dsn, dbUser=application.dbUser, dbPass=application.dbPass)>
      </cfif>
    </cflock>
  </cfif>
  <cfset request.youtubeLimitExceeded = false>
  <cfset request.youtubeApiConfigured = false>
  <cftry>
    <cfset application.videoSettings = application.videoApi.getSettings()>
    <cfset application.youtubeApiKey = application.videoSettings.youtubeAPI>
    <cfset request.videoSource = application.videoSettings.source>
    <cfset request.videoSourceLabel = application.videoApi.sourceLabel(request.videoSource)>
    <cfset request.youtubeApiConfigured = application.videoSettings.configured>
    <cfcatch>
      <cfset request.videoSource = "youtube">
      <cfset request.videoSourceLabel = "YouTube">
      <cfset request.youtubeApiConfigured = false>
    </cfcatch>
  </cftry>
  <cfquery datasource="#request.dsn#" username="#request.user#" password="#request.pass#" name="getemailsettings">
	SELECT * from mailsettings
  </cfquery>
  <cfif getemailsettings.recordcount>
  <cfoutput query="getemailsettings">
    <cfif #getemailsettings.usethis# EQ 1>
      <cfif #getemailsettings.alais# IS "">
        <cfset request.w = "#lcase(getemailsettings.msendusername)#">
        <cfelse>
        <cfset request.w = "#getemailsettings.alais# <#lcase(getemailsettings.msendusername)#>">
      </cfif>
      <cfset request.Mailpass = "#getemailsettings.password#">
      <cfset request.MailUser = "#lcase(getemailsettings.username)#">
      <cfset request.MServer = "#getemailsettings.MailServer#">
      <cfset request.MPort = "#getemailsettings.port#">
      <cfset request.Mfailto = "#getemailsettings.err#">
    </cfif>
  </cfoutput>
  </cfif>
  <cfset request.startTimer = getTickCount()>
  <cfset request.emailOwner = "urname@urdomain.com">
  <!--- User and i18n services (for auth, playlists, translations) --->
  <cfif NOT structKeyExists(request, "userService")>
    <cfset request.userService = createObject("component", "admin.com.User").init(dsn=request.dsn, dbUser=request.user, dbPass=request.pass)>
  </cfif>
  <cfif NOT structKeyExists(request, "i18n")>
    <cfset request.i18n = createObject("component", "admin.com.I18n").init(dsn=request.dsn, dbUser=request.user, dbPass=request.pass)>
  </cfif>
  <!--- Current language for translations (user preference or default) --->
  <cfif NOT structKeyExists(request, "currentLanguageId")>
    <cfset request.currentLanguageId = request.i18n.getDefaultLanguageId()>
    <cfif isDefined("session.user") AND structKeyExists(session.user, "id")>
      <cftry>
        <cfset _prof = request.userService.getUserById(session.user.id)>
        <cfif _prof.recordCount AND isNumeric(_prof.language_id) AND _prof.language_id GT 0>
          <cfset request.currentLanguageId = _prof.language_id>
        </cfif>
        <cfcatch></cfcatch>
      </cftry>
    </cfif>
  </cfif>
  <!--- Translation helper: request.t(key, default) for use in templates --->
  <cfif NOT structKeyExists(request, "t")>
    <cfset request.t = function(k, d){ return request.i18n.getTranslation(request.currentLanguageId, k, d); }>
  </cfif>
  <cfreturn true>
</cffunction>
<cffunction name="onRequestEnd" returntype="void">
  <!--- Write any code that needs to run when the page request ends. This replaces onRequestEnd.cfm --->
</cffunction>
<!---<cffunction  name="onError" output="true">
  <cfargument name="exception" required=true/>
  <cfargument name="eventName" type="String" required=true/>
  <cfif (trim(arguments.eventName) IS NOT "onSessionEnd") AND (trim(arguments.eventName) IS NOT "onApplicationEnd")>
    <cflog file="#this.name#" type="error"
                text="Event name: #arguments.eventName#" >
    <cflog file="#this.name#" type="error"
                text="Message: #arguments.exception.message#">
    <cfoutput>
      <h2>An unexpected error occurred.</h2>
      <p>Please provide the following information to technical support:</p>
      <p>Error Event:#arguments.eventName#</p>
      <p>Error details:</p>
    </cfoutput>
    <cfdump var=#arguments.exception#>
    <cfelseif (arguments.eventName IS "onApplicationEnd")>
    <cflog file="#this.name#" type="Information"
            text="Application #this.name# Ended" >
  </cfif>
</cffunction>
---></cfcomponent>
