<cfcomponent output="false" hint="User auth, profile, playlists, and video views.">
	<cfset variables.dsn = "">
	<cfset variables.dbUser = "">
	<cfset variables.dbPass = "">

	<cffunction name="init" access="public" returntype="any" output="false">
		<cfargument name="dsn" type="string" required="true">
		<cfargument name="dbUser" type="string" required="false" default="">
		<cfargument name="dbPass" type="string" required="false" default="">
		<cfset variables.dsn = arguments.dsn>
		<cfset variables.dbUser = arguments.dbUser>
		<cfset variables.dbPass = arguments.dbPass>
		<cfreturn this>
	</cffunction>

	<cffunction name="hashPassword" access="private" returntype="string" output="false">
		<cfargument name="password" type="string" required="true">
		<cfif isDefined("generateBCryptHash")>
			<cfreturn generateBCryptHash(arguments.password, 10)>
		</cfif>
		<cfreturn hash(arguments.password, "SHA-256")>
	</cffunction>

	<cffunction name="verifyPassword" access="private" returntype="boolean" output="false">
		<cfargument name="password" type="string" required="true">
		<cfargument name="storedHash" type="string" required="true">
		<cfif NOT len(trim(arguments.storedHash))><cfreturn false></cfif>
		<cfif isDefined("isBCryptHash") AND isBCryptHash(arguments.storedHash)>
			<cfreturn checkBCryptHash(arguments.password, arguments.storedHash)>
		</cfif>
		<cfreturn hash(arguments.password, "SHA-256") EQ arguments.storedHash>
	</cffunction>

	<!--- Login: match email or nusername; verify password against plainparted (plain) OR npwd (hashed) --->
	<cffunction name="login" access="public" returntype="struct" output="false">
		<cfargument name="email" type="string" required="true">
		<cfargument name="password" type="string" required="true">
		<cfset var q = "">
		<cfset var out = { success = false, user = {}, message = "" }>
		<cfset arguments.email = trim(arguments.email)>
		<cfif NOT len(arguments.email) OR NOT len(arguments.password)>
			<cfset out.message = "Email and password are required.">
			<cfreturn out>
		</cfif>
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT ID, emailaddress, nusername, npwd, plainparted, display_name, firstname, lastname, role, valid, isaccountlogged, accountlogintime, howmanytries
			FROM users
			WHERE LOWER(TRIM(emailaddress)) = <cfqueryparam cfsqltype="cf_sql_varchar" value="#lcase(arguments.email)#">
			   OR LOWER(TRIM(nusername)) = <cfqueryparam cfsqltype="cf_sql_varchar" value="#lcase(arguments.email)#">
			LIMIT 1
		</cfquery>
		<cfif q.recordCount EQ 0>
			<cfset out.message = "Invalid email or password.">
			<cfreturn out>
		</cfif>
		<cfif NOT (isNumeric(q.valid) AND q.valid EQ 1)>
			<cfset out.message = "This account is suspended.">
			<cfreturn out>
		</cfif>
		<!--- Lockout: if locked, allow after 15 min --->
		<cfif len(trim(q.isaccountlogged)) AND trim(q.isaccountlogged) EQ "1" AND isDate(q.accountlogintime)>
			<cfset lockUntil = dateAdd("n", 15, q.accountlogintime)>
			<cfif now() LT lockUntil>
				<cfset out.message = "Account temporarily locked. Try again after 15 minutes.">
				<cfreturn out>
			</cfif>
			<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				UPDATE users SET howmanytries = '5', isaccountlogged = '0', accountlogintime = NULL WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#q.ID#">
			</cfquery>
			<cfset q.howmanytries = 5>
		</cfif>
		<cfset passwordOk = false>
		<cfif len(trim(q.plainparted)) AND arguments.password EQ trim(q.plainparted)>
			<cfset passwordOk = true>
		</cfif>
		<cfif NOT passwordOk AND len(trim(q.npwd))>
			<cfset passwordOk = verifyPassword(arguments.password, trim(q.npwd))>
		</cfif>
		<cfif NOT passwordOk>
			<cfset triesLeft = max(0, val(q.howmanytries) - 1)>
			<cfif triesLeft EQ 0>
				<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
					UPDATE users SET howmanytries = '0', isaccountlogged = '1', accountlogintime = NOW() WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#q.ID#">
				</cfquery>
				<cfset out.message = "Account temporarily locked. Try again after 15 minutes.">
			<cfelse>
				<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
					UPDATE users SET howmanytries = <cfqueryparam cfsqltype="cf_sql_varchar" value="#triesLeft#"> WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#q.ID#">
				</cfquery>
				<cfset out.message = "Invalid email or password. #triesLeft# attempt(s) left.">
			</cfif>
			<cfreturn out>
		</cfif>
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			UPDATE users SET howmanytries = '5', isaccountlogged = '0', accountlogintime = NULL, lastlogin = NOW() WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#q.ID#">
		</cfquery>
		<cfset out.success = true>
		<cfset out.user = { id = q.ID, email = trim(q.emailaddress), display_name = trim(q.display_name), role = trim(q.role) }>
		<cfif NOT len(out.user.display_name) AND (len(trim(q.firstname)) OR len(trim(q.lastname)))>
			<cfset out.user.display_name = trim(trim(q.firstname) & " " & trim(q.lastname))>
		</cfif>
		<cfif NOT len(out.user.display_name)><cfset out.user.display_name = out.user.email></cfif>
		<cfreturn out>
	</cffunction>

	<cffunction name="register" access="public" returntype="struct" output="false">
		<cfargument name="email" type="string" required="true">
		<cfargument name="password" type="string" required="true">
		<cfargument name="displayName" type="string" required="false" default="">
		<cfset var q = "">
		<cfset var out = { success = false, user = {}, message = "" }>
		<cfset arguments.email = trim(arguments.email)>
		<cfif NOT len(arguments.email) OR NOT len(arguments.password)>
			<cfset out.message = "Email and password are required.">
			<cfreturn out>
		</cfif>
		<cfif len(arguments.password) LT 6>
			<cfset out.message = "Password must be at least 6 characters.">
			<cfreturn out>
		</cfif>
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT ID FROM users WHERE LOWER(TRIM(emailaddress)) = <cfqueryparam cfsqltype="cf_sql_varchar" value="#lcase(arguments.email)#"> LIMIT 1
		</cfquery>
		<cfif q.recordCount GT 0>
			<cfset out.message = "An account with this email already exists.">
			<cfreturn out>
		</cfif>
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#" result="r">
			INSERT INTO users (emailaddress, nusername, npwd, plainparted, role, valid, display_name, firstname, lastname)
			VALUES (
				<cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.email#">,
				<cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.email#">,
				<cfqueryparam cfsqltype="cf_sql_varchar" value="#hashPassword(arguments.password)#">,
				<cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.password#">,
				<cfqueryparam cfsqltype="cf_sql_varchar" value="user">,
				1,
				<cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.displayName)#" null="#NOT len(trim(arguments.displayName))#">,
				NULL,
				NULL
			)
		</cfquery>
		<cfset out.success = true>
		<cfset out.user = { id = (structKeyExists(r, "GENERATEDKEY") ? r.GENERATEDKEY : r.GENERATED_KEY), email = arguments.email, display_name = trim(arguments.displayName), role = "user" }>
		<cfif NOT len(out.user.display_name)><cfset out.user.display_name = out.user.email></cfif>
		<cfreturn out>
	</cffunction>

	<cffunction name="createPasswordResetToken" access="public" returntype="struct" output="false">
		<cfargument name="email" type="string" required="true">
		<cfset var out = { success = false, token = "", userId = 0, email = "" }>
		<cfset var token = hash(createUUID() & rand() & now(), "SHA-256")>
		<cfset var expires = dateAdd("h", 1, now())>
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT ID, emailaddress FROM users WHERE LOWER(TRIM(emailaddress)) = <cfqueryparam cfsqltype="cf_sql_varchar" value="#lcase(trim(arguments.email))#"> LIMIT 1
		</cfquery>
		<cfif q.recordCount EQ 0><cfreturn out></cfif>
		<cftry>
			<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				UPDATE users SET reset_token = <cfqueryparam cfsqltype="cf_sql_varchar" value="#token#">, reset_expires = <cfqueryparam cfsqltype="cf_sql_timestamp" value="#expires#"> WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#q.ID#">
			</cfquery>
			<cfset out.success = true>
			<cfset out.token = token>
			<cfset out.userId = q.ID>
			<cfset out.email = trim(q.emailaddress)>
			<cfcatch></cfcatch>
		</cftry>
		<cfreturn out>
	</cffunction>

	<cffunction name="getUserIdFromResetToken" access="public" returntype="numeric" output="false">
		<cfargument name="token" type="string" required="true">
		<cfset var q = "">
		<cfif NOT len(trim(arguments.token))><cfreturn 0></cfif>
		<cftry>
			<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				SELECT ID FROM users WHERE reset_token = <cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.token)#"> AND reset_expires > NOW() LIMIT 1
			</cfquery>
			<cfif q.recordCount><cfreturn q.ID></cfif>
			<cfcatch></cfcatch>
		</cftry>
		<cfreturn 0>
	</cffunction>

	<cffunction name="clearResetToken" access="public" returntype="void" output="false">
		<cfargument name="userId" type="numeric" required="true">
		<cftry>
			<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				UPDATE users SET reset_token = NULL, reset_expires = NULL WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
			</cfquery>
			<cfcatch></cfcatch>
		</cftry>
	</cffunction>

	<cffunction name="setPassword" access="public" returntype="boolean" output="false">
		<cfargument name="userId" type="numeric" required="true">
		<cfargument name="newPassword" type="string" required="true">
		<cfif len(arguments.newPassword) LT 6><cfreturn false></cfif>
		<cftry>
			<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				UPDATE users SET npwd = <cfqueryparam cfsqltype="cf_sql_varchar" value="#hashPassword(arguments.newPassword)#">, plainparted = <cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.newPassword#">, reset_token = NULL, reset_expires = NULL WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
			</cfquery>
			<cfreturn true>
			<cfcatch><cfreturn false></cfcatch>
		</cftry>
	</cffunction>

	<cffunction name="getUserById" access="public" returntype="query" output="false">
		<cfargument name="userId" type="numeric" required="true">
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT u.ID AS id, u.emailaddress AS email, u.nusername, u.display_name, u.firstname, u.lastname, u.role, u.valid,
				u.bio, p.theme_id, p.language_id, p.avatar_url
			FROM users u
			LEFT JOIN user_profiles p ON p.user_id = u.ID
			WHERE u.ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
			LIMIT 1
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="updateProfile" access="public" returntype="void" output="false">
		<cfargument name="userId" type="numeric" required="true">
		<cfargument name="displayName" type="string" required="false" default="">
		<cfargument name="themeId" type="any" required="false" default="">
		<cfargument name="languageId" type="any" required="false" default="">
		<cfargument name="bio" type="string" required="false" default="">
		<cfargument name="firstname" type="string" required="false" default="">
		<cfargument name="lastname" type="string" required="false" default="">
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			UPDATE users SET display_name = <cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.displayName)#" null="#NOT len(trim(arguments.displayName))#">,
				firstname = <cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.firstname)#" null="#NOT len(trim(arguments.firstname))#">,
				lastname = <cfqueryparam cfsqltype="cf_sql_varchar" value="#trim(arguments.lastname)#" null="#NOT len(trim(arguments.lastname))#">,
				bio = <cfqueryparam cfsqltype="cf_sql_varchar" value="#left(trim(arguments.bio), 500)#" null="#NOT len(trim(arguments.bio))#">
			WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
		</cfquery>
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			INSERT INTO user_profiles (user_id, theme_id, language_id, updated_at)
			VALUES (<cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">, <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.themeId#" null="#NOT len(arguments.themeId)#">, <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.languageId#" null="#NOT len(arguments.languageId)#">, NOW())
			ON DUPLICATE KEY UPDATE
				theme_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.themeId#" null="#NOT len(arguments.themeId)#">,
				language_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.languageId#" null="#NOT len(arguments.languageId)#">,
				updated_at = NOW()
		</cfquery>
	</cffunction>

	<cffunction name="getPlaylists" access="public" returntype="query" output="false">
		<cfargument name="userId" type="numeric" required="true">
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT id, name, is_public, sort_order, created_at,
				(SELECT COUNT(*) FROM playlist_items WHERE playlist_id = playlists.id) AS item_count
			FROM playlists
			WHERE user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
			ORDER BY sort_order ASC, name ASC
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="createPlaylist" access="public" returntype="numeric" output="false">
		<cfargument name="userId" type="numeric" required="true">
		<cfargument name="name" type="string" required="true">
		<cfset var r = "">
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#" result="r">
			INSERT INTO playlists (user_id, name) VALUES (<cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">, <cfqueryparam cfsqltype="cf_sql_varchar" value="#left(trim(arguments.name), 200)#">)
		</cfquery>
		<cfreturn structKeyExists(r, "GENERATEDKEY") ? r.GENERATEDKEY : r.GENERATED_KEY>
	</cffunction>

	<cffunction name="deletePlaylist" access="public" returntype="boolean" output="false">
		<cfargument name="playlistId" type="numeric" required="true">
		<cfargument name="userId" type="numeric" required="true">
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			DELETE FROM playlist_items WHERE playlist_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.playlistId#">
		</cfquery>
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#" result="delRes">
			DELETE FROM playlists WHERE id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.playlistId#"> AND user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
		</cfquery>
		<cfreturn delRes.RECORDCOUNT GT 0>
	</cffunction>

	<cffunction name="addToPlaylist" access="public" returntype="struct" output="false" hint="Returns { success: boolean, added: boolean, message: 'added'|'already_in_playlist'|'playlist_not_found' }.">
		<cfargument name="playlistId" type="numeric" required="true">
		<cfargument name="userId" type="numeric" required="true">
		<cfargument name="videoId" type="string" required="true">
		<cfargument name="videoTitle" type="string" required="false" default="">
		<cfset var out = { success = false, added = false, message = "playlist_not_found" }>
		<cfset var q = "">
		<cfset var vid = trim(left(arguments.videoId, 100))>
		<cfif NOT len(vid)>
			<cfreturn out>
		</cfif>
		<!--- 1. Verify playlist exists and belongs to this user --->
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT id, user_id FROM playlists
			WHERE id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.playlistId#">
			AND user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
			LIMIT 1
		</cfquery>
		<cfif q.recordCount EQ 0>
			<cfreturn out>
		</cfif>
		<!--- 2. Check for duplicate: video already in this playlist (no repeated saves) --->
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT id FROM playlist_items
			WHERE playlist_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.playlistId#">
			AND video_id = <cfqueryparam cfsqltype="cf_sql_varchar" value="#vid#">
			LIMIT 1
		</cfquery>
		<cfif q.recordCount GT 0>
			<cfset out.success = true>
			<cfset out.added = false>
			<cfset out.message = "already_in_playlist">
			<cfreturn out>
		</cfif>
		<!--- 3. Insert once --->
		<cftry>
			<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				INSERT INTO playlist_items (playlist_id, video_id, video_title)
				VALUES (
					<cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.playlistId#">,
					<cfqueryparam cfsqltype="cf_sql_varchar" value="#vid#">,
					<cfqueryparam cfsqltype="cf_sql_varchar" value="#left(trim(arguments.videoTitle), 500)#" null="#NOT len(trim(arguments.videoTitle))#">
				)
			</cfquery>
			<cfset out.success = true>
			<cfset out.added = true>
			<cfset out.message = "added">
			<cfcatch>
				<cfset out.success = false>
				<cfset out.added = false>
				<cfset out.message = "playlist_not_found">
			</cfcatch>
		</cftry>
		<cfreturn out>
	</cffunction>

	<cffunction name="getPlaylistItems" access="public" returntype="query" output="false">
		<cfargument name="playlistId" type="numeric" required="true">
		<cfargument name="userId" type="numeric" required="true">
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT pi.id, pi.video_id, pi.video_title, pi.added_at
			FROM playlist_items pi
			INNER JOIN playlists p ON p.id = pi.playlist_id AND p.user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
			WHERE pi.playlist_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.playlistId#">
			ORDER BY pi.sort_order ASC, pi.added_at ASC
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="removeFromPlaylist" access="public" returntype="boolean" output="false">
		<cfargument name="playlistItemId" type="numeric" required="true">
		<cfargument name="userId" type="numeric" required="true">
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT pi.id FROM playlist_items pi INNER JOIN playlists p ON p.id = pi.playlist_id AND p.user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#"> WHERE pi.id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.playlistItemId#"> LIMIT 1
		</cfquery>
		<cfif q.recordCount EQ 0><cfreturn false></cfif>
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			DELETE FROM playlist_items WHERE id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.playlistItemId#">
		</cfquery>
		<cfreturn true>
	</cffunction>

	<cffunction name="recordVideoView" access="public" returntype="void" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfargument name="userId" type="any" required="false" default="">
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			INSERT INTO video_views (video_id, user_id) VALUES (<cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.videoId#">, <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#" null="#NOT len(arguments.userId)#">)
		</cfquery>
	</cffunction>

	<cffunction name="getVideoViewCount" access="public" returntype="numeric" output="false">
		<cfargument name="videoId" type="string" required="true">
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT COUNT(*) AS cnt FROM video_views WHERE video_id = <cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.videoId#">
		</cfquery>
		<cfreturn q.recordCount ? q.cnt : 0>
	</cffunction>

	<cffunction name="submitVideoRating" access="public" returntype="struct" output="false" hint="One vote per user per video. Returns { success, alreadyRated, averageRating, ratingCount }.">
		<cfargument name="videoId" type="string" required="true">
		<cfargument name="userId" type="numeric" required="true">
		<cfargument name="rating" type="numeric" required="true">
		<cfset var out = { success = false, alreadyRated = false, averageRating = 0, ratingCount = 0 }>
		<cfset var vid = trim(left(arguments.videoId, 100))>
		<cfset var r = max(1, min(5, int(arguments.rating)))>
		<cfset var q = "">
		<cfif NOT len(vid)><cfreturn out></cfif>
		<!--- Check if this user already rated this video (one time only) --->
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT id FROM video_ratings
			WHERE video_id = <cfqueryparam cfsqltype="cf_sql_varchar" value="#vid#">
			AND user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
			LIMIT 1
		</cfquery>
		<cfif q.recordCount GT 0>
			<cfset out.alreadyRated = true>
			<cfset q = getVideoRating(arguments.videoId)>
			<cfif isStruct(q)>
				<cfset out.averageRating = q.averageRating>
				<cfset out.ratingCount = q.ratingCount>
			</cfif>
			<cfreturn out>
		</cfif>
		<cftry>
			<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				INSERT INTO video_ratings (video_id, user_id, rating)
				VALUES (<cfqueryparam cfsqltype="cf_sql_varchar" value="#vid#">, <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">, <cfqueryparam cfsqltype="cf_sql_tinyint" value="#r#">)
			</cfquery>
			<cfset out.success = true>
			<cfset q = getVideoRating(arguments.videoId)>
			<cfif isStruct(q)>
				<cfset out.averageRating = q.averageRating>
				<cfset out.ratingCount = q.ratingCount>
			</cfif>
			<cfcatch>
				<cfset out.success = false>
			</cfcatch>
		</cftry>
		<cfreturn out>
	</cffunction>

	<cffunction name="getVideoRating" access="public" returntype="struct" output="false" hint="Returns { averageRating, ratingCount, userRating } for a video.">
		<cfargument name="videoId" type="string" required="true">
		<cfargument name="userId" type="numeric" required="false" default="0">
		<cfset var out = { averageRating = 0, ratingCount = 0, userRating = 0 }>
		<cfset var q = "">
		<cfset var vid = trim(left(arguments.videoId, 100))>
		<cfif NOT len(vid)><cfreturn out></cfif>
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT COALESCE(AVG(rating), 0) AS avg_rating, COUNT(*) AS cnt
			FROM video_ratings
			WHERE video_id = <cfqueryparam cfsqltype="cf_sql_varchar" value="#vid#">
		</cfquery>
		<cfif q.recordCount>
			<cfset out.averageRating = round(q.avg_rating * 10) / 10>
			<cfset out.ratingCount = q.cnt>
		</cfif>
		<cfif arguments.userId GT 0>
			<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				SELECT rating FROM video_ratings
				WHERE video_id = <cfqueryparam cfsqltype="cf_sql_varchar" value="#vid#">
				AND user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
				LIMIT 1
			</cfquery>
			<cfif q.recordCount><cfset out.userRating = q.rating></cfif>
		</cfif>
		<cfreturn out>
	</cffunction>

	<cffunction name="logTellAFriend" access="public" returntype="void" output="false">
		<cfargument name="userId" type="any" required="false" default="">
		<cfargument name="videoId" type="string" required="true">
		<cfargument name="friendEmail" type="string" required="true">
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			INSERT INTO tell_a_friend_log (user_id, video_id, friend_email) VALUES (<cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#" null="#NOT len(arguments.userId)#">, <cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.videoId#">, <cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.friendEmail#">)
		</cfquery>
	</cffunction>

	<!--- Admin: list users (uses existing users table: ID, emailaddress, nusername, valid, role, lockout) --->
	<cffunction name="listUsers" access="public" returntype="query" output="false">
		<cfargument name="status" type="string" required="false" default="">
		<cfset var q = "">
		<cfquery name="q" datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			SELECT ID AS id, emailaddress AS email, nusername, firstname, lastname, display_name, role, valid, isaccountlogged, accountlogintime, howmanytries
			FROM users
			<cfif len(trim(arguments.status))>WHERE <cfif arguments.status EQ "active">valid = 1<cfelse>(valid IS NULL OR valid <> 1)</cfif></cfif>
			ORDER BY ID DESC
		</cfquery>
		<cfreturn q>
	</cffunction>

	<cffunction name="unlockUser" access="public" returntype="void" output="false">
		<cfargument name="userId" type="numeric" required="true">
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			UPDATE users SET howmanytries = '5', isaccountlogged = '0', accountlogintime = NULL WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
		</cfquery>
	</cffunction>

	<cffunction name="updateUserStatus" access="public" returntype="void" output="false">
		<cfargument name="userId" type="numeric" required="true">
		<cfargument name="status" type="string" required="true">
		<cfargument name="role" type="string" required="false" default="">
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			UPDATE users SET valid = <cfqueryparam cfsqltype="cf_sql_integer" value="#(arguments.status EQ 'active' ? 1 : 0)#">
			<cfif len(trim(arguments.role))>, role = <cfqueryparam cfsqltype="cf_sql_varchar" value="#arguments.role#"></cfif>
			WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
		</cfquery>
	</cffunction>

	<cffunction name="resetVideoViews" access="public" returntype="void" output="false">
		<cfargument name="userId" type="any" required="false" default="">
		<cfif len(arguments.userId)>
			<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				DELETE FROM video_views WHERE user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
			</cfquery>
		<cfelse>
			<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
				DELETE FROM video_views
			</cfquery>
		</cfif>
	</cffunction>

	<cffunction name="deleteUser" access="public" returntype="void" output="false">
		<cfargument name="userId" type="numeric" required="true">
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			DELETE FROM user_profiles WHERE user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
		</cfquery>
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			DELETE FROM playlist_items WHERE playlist_id IN (SELECT id FROM playlists WHERE user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">)
		</cfquery>
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			DELETE FROM playlists WHERE user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
		</cfquery>
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			DELETE FROM video_views WHERE user_id = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
		</cfquery>
		<cfquery datasource="#variables.dsn#" username="#variables.dbUser#" password="#variables.dbPass#">
			DELETE FROM users WHERE ID = <cfqueryparam cfsqltype="cf_sql_integer" value="#arguments.userId#">
		</cfquery>
	</cffunction>
</cfcomponent>
