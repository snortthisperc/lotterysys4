-- sv_database.lua - Database operations for the lottery system
LOTTERY.Database = LOTTERY.Database or {}

-- Initialize database
function LOTTERY.Database:Initialize()
    if not LOTTERY.Config then
        print("[Lottery] ERROR: Config not loaded, using SQLite for database")
        self:InitializeSQLite()
    elseif LOTTERY.Config.USE_MYSQL then
        self:InitializeMySQL()
    else
        self:InitializeSQLite()
    end
    
    self:CreateTables()
    print("[Lottery] Database initialized!")
end

function LOTTERY.Database:InitializeSQLite()
    self.db = sql
    self.isMySql = false
    print("[Lottery] Using SQLite database")
end

function LOTTERY.Database:InitializeMySQL()
    if not mysqloo then
        require("mysqloo")
        if not mysqloo then
            print("[Lottery] ERROR: MySQLOO module not found! Falling back to SQLite...")
            self:InitializeSQLite()
            return
        end
    end
    
    local config = LOTTERY.Config.MYSQL_CONFIG or {
        hostname = "localhost",
        username = "root",
        password = "",
        database = "lottery",
        port = 3306
    }
    
    self.db = mysqloo.connect(config.hostname, config.username, config.password, config.database, config.port)
    self.isMySql = true
    
    self.db.onConnected = function()
        print("[Lottery] Connected to MySQL database!")
    end
    
    self.db.onConnectionFailed = function(db, err)
        print("[Lottery] MySQL connection failed: " .. err)
        print("[Lottery] Falling back to SQLite...")
        self:InitializeSQLite()
    end
    
    self.db:connect()
end

function LOTTERY.Database:CreateTables()
    local queries = {
        -- SQLite version
        sqlite = {
            [[CREATE TABLE IF NOT EXISTS lottery_history (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                lottery_type VARCHAR(50),
                winner_steamid VARCHAR(50),
                winner_name VARCHAR(100),
                prize_amount INTEGER,
                participants INTEGER,
                total_entries INTEGER,
                timestamp INTEGER
            )]],
            
            [[CREATE TABLE IF NOT EXISTS lottery_stats (
                steamid VARCHAR(50) PRIMARY KEY,
                name VARCHAR(100),
                total_winnings INTEGER DEFAULT 0,
                total_spent INTEGER DEFAULT 0,
                times_won INTEGER DEFAULT 0,
                times_participated INTEGER DEFAULT 0,
                biggest_win INTEGER DEFAULT 0,
                last_updated INTEGER
            )]],
            
            [[CREATE TABLE IF NOT EXISTS lottery_entries (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                lottery_id INTEGER,
                steamid VARCHAR(50),
                name VARCHAR(100),
                entries INTEGER DEFAULT 1,
                timestamp INTEGER
            )]]
        },
        
        -- MySQL version
        mysql = {
            [[CREATE TABLE IF NOT EXISTS lottery_history (
                id INT AUTO_INCREMENT PRIMARY KEY,
                lottery_type VARCHAR(50),
                winner_steamid VARCHAR(50),
                winner_name VARCHAR(100),
                prize_amount INT,
                participants INT,
                total_entries INT,
                timestamp INT
            )]],
            
            [[CREATE TABLE IF NOT EXISTS lottery_stats (
                steamid VARCHAR(50) PRIMARY KEY,
                name VARCHAR(100),
                total_winnings INT DEFAULT 0,
                total_spent INT DEFAULT 0,
                times_won INT DEFAULT 0,
                times_participated INT DEFAULT 0,
                biggest_win INT DEFAULT 0,
                last_updated INT
            )]],
            
            [[CREATE TABLE IF NOT EXISTS lottery_entries (
                id INT AUTO_INCREMENT PRIMARY KEY,
                lottery_id INT,
                steamid VARCHAR(50),
                name VARCHAR(100),
                entries INT DEFAULT 1,
                timestamp INT
            )]]
        }
    }
    
    local querySet = self.isMySql and queries.mysql or queries.sqlite
    
    for _, query in pairs(querySet) do
        self:Query(query)
    end
end

-- Helper function to execute queries based on database type
function LOTTERY.Database:Query(query, callback)
    if self.isMySql then
        local q = self.db:query(query)
        if callback then
            q.onSuccess = function(q, data)
                callback(data)
            end
            q.onError = function(q, err)
                print("[Lottery] MySQL query error: " .. err)
                callback(nil)
            end
        end
        q:start()
    else
        local result = sql.Query(query)
        if sql.LastError() and sql.LastError() ~= "" then
            print("[Lottery] SQLite query error: " .. sql.LastError())
            if callback then callback(nil) end
        elseif callback then
            callback(result)
        end
    end
end

-- Save lottery result
function LOTTERY.Database:SaveLotteryResult(lottery_type, winner, prize, participants, total_entries)
    if not IsValid(winner) then return end
    
    local steamid = winner:SteamID()
    local name = winner:Name()
    local timestamp = os.time()
    
    -- Sanitize inputs
    local safe_lottery_type = self.isMySql and self.db:escape(lottery_type) or sql.SQLStr(lottery_type, true)
    local safe_steamid = self.isMySql and self.db:escape(steamid) or sql.SQLStr(steamid, true)
    local safe_name = self.isMySql and self.db:escape(name) or sql.SQLStr(name, true)
    
    -- Save to history
    local historyQuery = string.format([[
        INSERT INTO lottery_history 
        (lottery_type, winner_steamid, winner_name, prize_amount, participants, total_entries, timestamp)
        VALUES ('%s', '%s', '%s', %d, %d, %d, %d)
    ]], safe_lottery_type, safe_steamid, safe_name, prize, participants, total_entries, timestamp)
    
    self:Query(historyQuery)
    
    -- Update winner stats
    local statsQuery
    if self.isMySql then
        statsQuery = string.format([[
            INSERT INTO lottery_stats 
            (steamid, name, total_winnings, times_won, last_updated, biggest_win)
            VALUES ('%s', '%s', %d, 1, %d, %d)
            ON DUPLICATE KEY UPDATE
            total_winnings = total_winnings + %d,
            times_won = times_won + 1,
            name = '%s',
            last_updated = %d,
            biggest_win = GREATEST(biggest_win, %d)
        ]], safe_steamid, safe_name, prize, timestamp, prize, prize, safe_name, timestamp, prize)
    else
        statsQuery = string.format([[
            INSERT OR REPLACE INTO lottery_stats 
            (steamid, name, total_winnings, total_spent, times_won, times_participated, biggest_win, last_updated)
            VALUES (
                '%s', '%s',
                COALESCE((SELECT total_winnings FROM lottery_stats WHERE steamid = '%s'), 0) + %d,
                COALESCE((SELECT total_spent FROM lottery_stats WHERE steamid = '%s'), 0),
                COALESCE((SELECT times_won FROM lottery_stats WHERE steamid = '%s'), 0) + 1,
                COALESCE((SELECT times_participated FROM lottery_stats WHERE steamid = '%s'), 0),
                MAX(COALESCE((SELECT biggest_win FROM lottery_stats WHERE steamid = '%s'), 0), %d),
                %d
            )
        ]], safe_steamid, safe_name, safe_steamid, prize, safe_steamid, safe_steamid, safe_steamid, safe_steamid, prize, timestamp)
    end
    
    self:Query(statsQuery)
end

-- Get lottery history
function LOTTERY.Database:GetHistory(limit, callback)
    limit = limit or 50
    local query = string.format("SELECT * FROM lottery_history ORDER BY timestamp DESC LIMIT %d", limit)
    
    self:Query(query, function(data)
        callback(data or {})
    end)
end

-- Get leaderboard
function LOTTERY.Database:GetLeaderboard(type, limit, callback)
    limit = limit or 10
    local orderBy = "total_winnings"
    
    if type == "wins" then orderBy = "times_won"
    elseif type == "participation" then orderBy = "times_participated"
    elseif type == "biggest" then orderBy = "biggest_win" end
    
    local query = string.format("SELECT * FROM lottery_stats ORDER BY %s DESC LIMIT %d", orderBy, limit)
    
    self:Query(query, function(data)
        callback(data or {})
    end)
end

-- Update player participation
function LOTTERY.Database:UpdateParticipation(ply, cost)
    if not IsValid(ply) then return end
    
    local steamid = ply:SteamID()
    local name = ply:Name()
    local timestamp = os.time()
    
    -- Sanitize inputs
    local safe_steamid = self.isMySql and self.db:escape(steamid) or sql.SQLStr(steamid, true)
    local safe_name = self.isMySql and self.db:escape(name) or sql.SQLStr(name, true)
    
    local query
    if self.isMySql then
        query = string.format([[
            INSERT INTO lottery_stats 
            (steamid, name, total_spent, times_participated, last_updated)
            VALUES ('%s', '%s', %d, 1, %d)
            ON DUPLICATE KEY UPDATE
            total_spent = total_spent + %d,
            times_participated = times_participated + 1,
            name = '%s',
            last_updated = %d
        ]], safe_steamid, safe_name, cost, timestamp, cost, safe_name, timestamp)
    else
        query = string.format([[
            INSERT OR REPLACE INTO lottery_stats 
            (steamid, name, total_winnings, total_spent, times_won, times_participated, biggest_win, last_updated)
            VALUES (
                '%s', '%s',
                COALESCE((SELECT total_winnings FROM lottery_stats WHERE steamid = '%s'), 0),
                COALESCE((SELECT total_spent FROM lottery_stats WHERE steamid = '%s'), 0) + %d,
                COALESCE((SELECT times_won FROM lottery_stats WHERE steamid = '%s'), 0),
                COALESCE((SELECT times_participated FROM lottery_stats WHERE steamid = '%s'), 0) + 1,
                COALESCE((SELECT biggest_win FROM lottery_stats WHERE steamid = '%s'), 0),
                %d
            )
        ]], safe_steamid, safe_name, safe_steamid, safe_steamid, cost, safe_steamid, safe_steamid, safe_steamid, timestamp)
    end
    
    self:Query(query)
end

function LOTTERY.Database:GetPlayerRank(steamid, callback)
    local safe_steamid = self.isMySql and self.db:escape(steamid) or sql.SQLStr(steamid, true)
    
    local rankQuery = string.format([[
        SELECT COUNT(*) as rank FROM lottery_stats 
        WHERE total_winnings > (
            SELECT COALESCE(total_winnings, 0) FROM lottery_stats WHERE steamid = '%s'
        )
    ]], safe_steamid)
    
    self:Query(rankQuery, function(data)
        local rank = 1 -- Default to 1st place if no data
        if data then
            if self.isMySql then
                rank = (data[1] and data[1].rank or 0) + 1
            else
                rank = (data[1] and data[1].rank or 0) + 1
            end
        end
        callback(rank)
    end)
end

function LOTTERY.Database:GetPlayerStats(steamid, callback)
    local safe_steamid = self.isMySql and self.db:escape(steamid) or sql.SQLStr(steamid, true)
    local query = string.format("SELECT * FROM lottery_stats WHERE steamid = '%s'", safe_steamid)
    
    self:Query(query, function(data)
        local stats = {}
        if data then
            if self.isMySql and data[1] then
                stats = data[1]
            elseif not self.isMySql then
                stats = data
            end
        end
        
        -- Add player rank
        self:GetPlayerRank(steamid, function(rank)
            stats.rank = rank
            callback(stats)
        end)
    end)
end

-- Add function to get global stats
function LOTTERY.Database:GetGlobalStats(callback)
    local queries = {
        total_players = "SELECT COUNT(DISTINCT steamid) as count FROM lottery_stats",
        average_prize = "SELECT AVG(prize_amount) as avg FROM lottery_history",
        most_active_player = "SELECT name FROM lottery_stats ORDER BY times_participated DESC LIMIT 1"
    }
    
    local results = {
        total_players = 0,
        average_prize = 0,
        most_active_player = "None"
    }
    
    if self.isMySql then
        -- For MySQL, we need to run queries in sequence
        self:Query(queries.total_players, function(data)
            if data and data[1] then
                results.total_players = tonumber(data[1].count) or 0
            end
            
            self:Query(queries.average_prize, function(data)
                if data and data[1] then
                    results.average_prize = tonumber(data[1].avg) or 0
                end
                
                self:Query(queries.most_active_player, function(data)
                    if data and data[1] then
                        results.most_active_player = data[1].name or "None"
                    end
                    callback(results)
                end)
            end)
        end)
    else
        -- For SQLite, we can run them directly
        local total = sql.QueryValue(queries.total_players)
        results.total_players = tonumber(total or "0")
        
        local avg = sql.QueryValue(queries.average_prize)
        results.average_prize = tonumber(avg or "0")
        
        local player = sql.QueryValue(queries.most_active_player)
        results.most_active_player = player or "None"
        
        callback(results)
    end
end

-- Log admin actions if needed
function LOTTERY.Database:LogAdminAction(ply, action)
    if not LOTTERY.Config or not LOTTERY.Config.LOG_ADMIN_ACTIONS_TO_DB then return end
    
    local steamid = IsValid(ply) and ply:SteamID() or "CONSOLE"
    local name = IsValid(ply) and ply:Name() or "Console"
    local timestamp = os.time()
    
    -- Sanitize inputs
    local safe_steamid = self.isMySql and self.db:escape(steamid) or sql.SQLStr(steamid, true)
    local safe_name = self.isMySql and self.db:escape(name) or sql.SQLStr(name, true)
    local safe_action = self.isMySql and self.db:escape(action) or sql.SQLStr(action, true)
    
    -- Create table if it doesn't exist
    local createTable = [[
        CREATE TABLE IF NOT EXISTS lottery_admin_logs (
            id INTEGER PRIMARY KEY ]] .. (self.isMySql and "AUTO_INCREMENT" or "AUTOINCREMENT") .. [[,
            steamid VARCHAR(50),
            name VARCHAR(100),
            action TEXT,
            timestamp INTEGER
        )
    ]]
    
    self:Query(createTable, function()
        local query = string.format([[
            INSERT INTO lottery_admin_logs (steamid, name, action, timestamp)
            VALUES ('%s', '%s', '%s', %d)
        ]], safe_steamid, safe_name, safe_action, timestamp)
        
        self:Query(query)
    end)
end

-- Initialize on server start with proper delay
hook.Add("Initialize", "LotteryDatabaseInit", function()
    timer.Simple(1, function() -- Wait for config to load
        if LOTTERY.Database then
            LOTTERY.Database:Initialize()
        end
    end)
end)
