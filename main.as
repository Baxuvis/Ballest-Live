const string VERSION = "0.5.6";
const double LOOK_RESEND_SECONDS = 5.0;
const double SYNC_LEAD = 3.0;              // seconds from the host's go signal to the auto Play on every client
const double ELIM_START_DELAY = 1.25;      // game countdown length after Play; starts an elimination round when the host spectates
const double READY_FALLBACK_DELAY = 0.6;   // start anyway this long after fg_go shows up if the G message was missed
const string GAME_FONT = "/Game/UI/Fonts/CocogoosePro.CocogoosePro";
const string LOBBY_MARK = "FG1";
const string CODE_PREFIX = "FGL1:";
const double TELEMETRY_INTERVAL = 0.135;
const double MIN_SEND_GAP = 0.125;
const double STALE_SECONDS = 1.8;
const int MAX_LABELS = 15;
const int MAX_FOUND = 3;
const int PHASE_LOBBY = 0;
const int PHASE_LOADING = 1;
const int PHASE_PLAYING = 2;
const string MODE_CASUAL = "casual";
const string MODE_COMPETITIVE = "competitive";
const string MODE_ELIMINATION = "elimination";
const int WORKSHOP_PAGE_SIZE = 50;
const int MAX_BLOB = 1500000;

UI::Window@ window;
UI::FooterButton@ menuButton;
UI::FooterButton@ footerButton;
UI::Text@ statusText;
UI::Text@ rosterText;
UI::Text@ trackText;
UI::Text@ detailText;
UI::Text@ ruleText;
UI::Text@ playlistText;
UI::Image@ trackImage;
UI::Button@ closeButton;
UI::Button@ createButton;
UI::Button@ inviteButton;
UI::Button@ copyButton;
UI::Button@ leaveButton;
UI::Button@ modeCasualButton;
UI::Button@ modeCompButton;
UI::Button@ modeElimButton;
array<UI::Button@> limitPresets;
UI::TextInput@ limitInput;
UI::Button@ limitApply;
array<UI::Button@> roundsPresets;
UI::Button@ addPlaylistButton;
UI::Button@ clearPlaylistButton;
UI::Button@ voteButton;
UI::TextInput@ codeInput;
UI::Button@ joinButton;
UI::Button@ findButton;
UI::Button@ nextOfficialButton;
UI::TextInput@ workshopInput;
UI::Button@ workshopSelectButton;
UI::Button@ workshopListButton;
UI::Button@ randomTrackButton;
UI::Button@ randomNewButton;
UI::Button@ startButton;
UI::Button@ continueButton;
UI::Button@ backButton;
UI::Button@ endRoundButton;
UI::Button@ trailToggleButton;

UI::Window@ workshopWindow;
UI::Text@ workshopPageText;
UI::Button@ workshopPrevButton;
UI::Button@ workshopNextButton;
UI::Button@ workshopRefreshButton;
UI::Button@ workshopCloseButton;
UI::TextInput@ workshopSearchInput;
int workshopView = -1;
int workshopPage = 0;
int workshopPages = 1;
bool workshopListDirty = true;
string lastWorkshopSearch = "";
array<string> installedIds;
array<string> installedTitles;
array<string> steamIds;
array<string> steamTitles;
array<string> viewIds;
array<string> viewTitles;
bool usingSteamList = false;
int steamTotal = 0;
int steamPages = 1;
int steamPage = 1;
int steamQuery = -1;
string steamListName = "";
int fallbackIndex = 0;
array<UI::Button@> pickerButtons;
array<string> pickerIds;
array<string> pickerTitles;
UI::Image@ workshopPreviewImage;
UI::Text@ workshopPreviewText;
string workshopPreviewKey = "";
string workshopPreviewPath = "";
double lastWorkshopPreviewPoll = -100;
int workshopDetailsQuery = -1;

UI::Window@ voteWindow;
UI::Text@ voteTitleText;
UI::Text@ voteStatusText;
array<UI::Button@> voteButtons;
array<UI::Image@> voteImages;
array<UI::Text@> voteCountTexts;
array<string> voteImagePaths;
UI::Button@ voteEndButton;
array<string> hostCandKind;
array<string> hostCandId;
array<string> hostCandName;
int hostCandCount = 0;
array<int> hostVoteCounts;
array<string> hostVoteVoterIds;
string voteSeenNonce = "";
string voteBuiltNonce = "";
int voteStyledChoice = -2;
double lastVoteImagePoll = -100;

UI::Window@ resultsWindow;
UI::Text@ resultsTitleText;
UI::Text@ resultsBodyText;
UI::Text@ resultsStatusText;
UI::Button@ resultsReplayButton;
UI::Button@ resultsVoteButton;
UI::Button@ resultsNextButton;
UI::Button@ resultsBackButton;

UI::Window@ hudWindow;
UI::Text@ hudTitleText;
UI::Text@ hudBodyText;
UI::Window@ readyWindow;
UI::Text@ readyTitleText;
UI::Text@ readyStatusText;
UI::Button@ readyButton;
UI::Button@ forceStartButton;
array<UI::Button@> foundButtons;
array<UI::Window@> labelWindows;
array<UI::Text@> labelTexts;
array<int> labelColors;
bool rosterChanged = true;

class FriendGhost {
    string id, name;
    int color = 0;
    string trackHash = "";
    double lastRecv = -100;
    double lastSeen = -100;
    double segStart = -100;
    double segDur = 0.17;
    double prevX = 0, prevY = 0, prevZ = 0;
    double targetX = 0, targetY = 0, targetZ = 0;
    double velX = 0, velY = 0, velZ = 0;
    bool hasPos = false;
    bool showing = false;
    int seq = -1;
    int state = 0;
    int cp = -1;
    int cpTotal = 0;
    double bestTime = 0;
    double elapsed = 0;
    int roundStatus = 0;
    double nameWidth = -1;
    bool elimOut = false;
    int ballId = 0;
    string look = "";                       // the friend's ball look token (Ghosts::MyLook JSON, from their L message)
    string ballLook = "";                   // the look the current ballId was built from ("" = not built yet)
    bool ballIsLive = false;                // ballId is a real player ball (Ghosts::LiveBall), not a plain sphere
    bool labelHidden = false;               // the real ball's own name tag is hidden (we draw our own coloured one)
    int trailId = 0;
    double lastTrail = -100;
    array<double> trail;
    string errNonce = "";
    string errText = "";
}

class ReplayBlob {
    string id;
    int total = 0;
    string digest = "";
    string data = "";
    string json = "";
    bool done = false;
    double lastAt = -100;
}

array<FriendGhost@> ghosts;
array<string> memberIds;
array<string> memberNames;
array<string> colorOrder;
int lobbyMemberCount = 0;
array<ReplayBlob@> blobs;

string notice = "";
double noticeUntil = 0;
double lastSendAt = -100;
double lastTelemetryAt = -100;
int telemetrySeq = 0;
double lastRosterAt = -100;
double lastMembersSync = -100;
string trackedLobbyId = "";

string publishedBy = "";
string selKind = "";
string selId = "";
string selName = "";
string hostPhase = "lobby";
string hostNonce = "";
int localPhase = PHASE_LOBBY;
string expectedNonce = "";
string expectedKind = "";
string expectedId = "";
int openingMapNumber = -1;
double loadingSince = -1;
double startedAt = -1;
double phaseSeenAt = -100;
bool errorSent = false;
string followNonce = "";
string lastGuestPhase = "";
string lastGuestNonce = "";

string myTrackKey = "";
string myTrackHash = "";

double foundStartedAt = -1;
array<string> foundIds;
array<string> foundLabels;
int pendingWorkshopQuery = -1;
string pendingWorkshopId = "";
array<string> officialIds;
bool officialLoaded = false;
double menuExitSince = -1;

string hostMode = MODE_CASUAL;
int hostLimit = 300;
int hostRounds = 5;
string hostMatch = "idle";
int hostRound = 0;
bool hostElimRoundDone = false;
string hostVote = "";
double hostVoteEnd = -1;
int hostVoteIdx = -1;

string lastMatchStateSeen = "";
bool matchRunning = false;
double matchStartLocal = -100;
double compDeadline = -100;
double localBest = -1;
int localRoundStatus = 0;
bool localElimOut = false;
bool localFinishedCaptured = false;
bool hadRaceActive = false;
int baselineFalls = 0;
int baselineRestarts = 0;
int baselineRespawns = 0;
int baselineRunId = -1;
string bestReplay = "";
double resultsAt = -100;
bool blobStartedThisMatch = false;

string sendPacked = "";
string sendDigest = "";
int sendTotal = 0;
int sendOffset = 0;
bool sendingBlob = false;
bool sendHeaderSent = false;
bool sendEndSent = false;
double lastBlobSendAt = -100;

bool replayActive = false;
double replayStartedAt = -100;
double replayMaxDur = 0;
array<int> replayBallIds;
double lastReplayPoll = -100;

array<string> playlistKind;
array<string> playlistId;
array<string> playlistName;

string styledMode = "";
int styledLimit = -1;
int styledRounds = -1;
string imageForKind = "";
string imageForId = "";
string imagePath = "";
double lastImagePoll = -100;
string lastHudText = "";
int myVoteIndex = -1;
string pendingVoteMsg = "";
string endRoundLabel = "End Round";
bool showTrails = true;                     // local view setting (F7 window button), saved in Storage
string trailToggleLabel = "Trails: On";
double compStartAt = -100;

// Synchronized start (Competitive / Elimination): ready check, 3 s countdown, then the game's own Play on every client.
array<string> hostReadyIds;
string publishedReady = "";
int publishedNeed = -1;
bool hostSyncActive = false;
double hostGoAt = -1;
int hostGSends = 0;
double hostGNextAt = -1;
bool localReady = false;
string pendingReadyMsg = "";
bool syncArmed = false;
bool syncReqOk = false;
double syncGoAt = -1;
double syncGiveUpAt = -1;
double syncSawGoAt = -1;
string syncHandledGo = "";
string syncNonce = "";
bool holdStartActive = false;
bool holdReleasedForRound = false;
bool elimSpectateOn = false;                 // OUT spectator: ball hidden and forced into the game's free camera

int randomPoolState = 0;            // 0 = not fetched, 1 = fetching subscribed workshop maps, 2 = pool ready
int randomQuery = -1;
array<string> randomWsIds;
array<string> randomWsTitles;

// Random New Map: newest workshop pool minus every lobby member's finished maps.
int randomNewState = 0;            // 0 idle, 1 fetching pool page + own subs, 2 waiting replies
int randomNewQuery = -1;
int randomNewPage = 1;
string randomNewBaseNonce = "";
string randomNewNonce = "";
string randomNewSendMsg = "";
int randomNewGSends = 0;
double randomNewNextAt = -1;
double randomNewStartedAt = -1;
array<string> randomNewPoolIds;
array<string> randomNewPoolTitles;
array<string> randomNewBlocked;
array<string> randomNewReplied;
array<string> randomNewWaitIds;
array<string> myFinishedIds;
string newMapQueryNonce = "";
array<string> newMapQueryIds;
string lastNewMapReplyNonce = "";
string pendingNewReply = "";
double nextNewReplyAt = 0;

bool camManual = false;
string camTargetId = "";
string camTargetName = "";
double camYaw = 0;
bool camHasPos = false;
double camX = 0, camY = 0, camZ = 0, camLookX = 0, camLookY = 0, camLookZ = 0;

string myLook = "";
string myLookMsg = "";
bool lookNeedSend = false;
double lastLookBroadcast = -100;
double lastLookTry = -100;


double Max(double a, double b) { return a > b ? a : b; }
double Min(double a, double b) { return a < b ? a : b; }
double Clamp(double v, double lo, double hi) { return v < lo ? lo : (v > hi ? hi : v); }
bool Finite(double v) { return v == v && Math::abs(v) < 100000000.0; }

string Trim(const string &in s) {
    string res = s;
    while (res.length() > 0 && " \t\r\n".findFirst(res.substr(0, 1)) >= 0) res = res.substr(1);
    while (res.length() > 0 && " \t\r\n".findFirst(res.substr(res.length() - 1, 1)) >= 0)
        res = res.substr(0, res.length() - 1);
    return res;
}

string Shorten(const string &in s, int maxLength) {
    if (int(s.length()) <= maxLength) return s;
    if (maxLength <= 1) return "";
    return s.substr(0, maxLength - 1) + "~";
}

string Lower(const string &in s) {
    string t = s;
    for (uint i = 0; i < t.length(); i++)
        if (t[i] >= 65 && t[i] <= 90) t[i] = t[i] + 32;
    return t;
}

string ParseLobbyCode(const string &in raw) {
    string s = Trim(raw);
    if (s.length() >= CODE_PREFIX.length() && s.substr(0, CODE_PREFIX.length()) == CODE_PREFIX)
        s = Trim(s.substr(CODE_PREFIX.length()));
    if (s == "" || s.length() > 24 || s.findFirstNotOf("0123456789") >= 0) return "";
    return s;
}

string ParseWorkshopId(const string &in raw) {
    string s = Trim(raw);
    if (s == "") return "";
    int at = s.findFirst("id=");
    if (at >= 0) s = s.substr(at + 3);
    while (s.length() > 0 && s.substr(0, 1).findFirst("0123456789") < 0) s = s.substr(1);
    string digits = "";
    for (uint i = 0; i < s.length(); i++) {
        string ch = s.substr(i, 1);
        if ("0123456789".findFirst(ch) >= 0) digits += ch;
        else break;
    }
    if (digits == "" || digits.length() > 20) return "";
    return digits;
}

int LimitPresetValue(uint i) {
    if (i == 0) return 180;
    if (i == 1) return 300;
    if (i == 2) return 600;
    return 900;
}

int RoundsPresetValue(uint i) {
    if (i == 0) return 3;
    if (i == 1) return 5;
    return 7;
}

bool InLobby() { return Together::LobbyState() == "in lobby"; }
bool Hosting() { return InLobby() && Together::IsLobbyOwner(); }

void Notice(const string &in text) {
    notice = text;
    noticeUntil = Host::Time() + 8.0;
}

void StylePanel(UI::Window@ panel, float x, float y) {
    panel.SetFont(GAME_FONT, "Regular");
    panel.SetAnchor(x, y);
    panel.SetPivot(x, y == 0.5f ? 0.5f : 0);
    panel.SetBackground(0.019f, 0.023f, 0.029f, 0.94f);
    panel.SetCornerRadius(8);
    panel.SetPadding(12, 9);
}

void Highlight(UI::Button@ button) {
    button.SetBackground(0.75f, 1.0f, 0.0f, 1.0f);
    button.SetTextColor(0.02f, 0.025f, 0.02f, 1.0f);
    button.SetCornerRadius(5);
}

void Secondary(UI::Button@ button) {
    button.SetBackground(0.095f, 0.115f, 0.14f, 1.0f);
    button.SetTextColor(0.90f, 0.92f, 0.95f, 1.0f);
    button.SetCornerRadius(5);
}

void Palette(int idx, double &out r, double &out g, double &out b) {
    int k = idx % 16;
    if (k < 0) k += 16;
    if (k == 0) { r = 0.74; g = 1.0; b = 0.12; }
    else if (k == 1) { r = 0.20; g = 0.78; b = 1.0; }
    else if (k == 2) { r = 1.0; g = 0.55; b = 0.15; }
    else if (k == 3) { r = 1.0; g = 0.35; b = 0.70; }
    else if (k == 4) { r = 0.64; g = 0.45; b = 1.0; }
    else if (k == 5) { r = 1.0; g = 0.90; b = 0.25; }
    else if (k == 6) { r = 0.30; g = 1.0; b = 0.50; }
    else if (k == 7) { r = 1.0; g = 0.35; b = 0.30; }
    else if (k == 8) { r = 0.35; g = 0.65; b = 1.0; }
    else if (k == 9) { r = 0.20; g = 0.95; b = 0.85; }
    else if (k == 10) { r = 1.0; g = 0.68; b = 0.48; }
    else if (k == 11) { r = 0.80; g = 0.62; b = 1.0; }
    else if (k == 12) { r = 0.62; g = 0.95; b = 0.25; }
    else if (k == 13) { r = 1.0; g = 0.48; b = 0.42; }
    else if (k == 14) { r = 0.35; g = 1.0; b = 0.72; }
    else { r = 1.0; g = 0.78; b = 0.35; }
}

int ColorIndex(const string &in id) {
    int h = 0;
    for (uint i = 0; i < id.length(); i++) {
        string ch = id.substr(i, 1);
        for (int d = 0; d < 10; d++) {
            if (ch == "" + d) { h = (h * 31 + d) % 16; break; }
        }
    }
    if (h < 0) h = -h;
    return h % 16;
}

int MemberColorIndex(const string &in id) {
    for (uint i = 0; i < colorOrder.length(); i++) {
        if (colorOrder[i] == id) return int(i) % 16;
    }
    return ColorIndex(id);
}

string TrackHash(const string &in key) {
    if (key == "") return "";
    return Data::Digest(key).substr(0, 12);
}

string TrackImagePath(const string &in kind, const string &in id) {
    if (kind == "official") return Tracks::Image(id);
    if (kind == "workshop") return Workshop::Image(id);
    return "";
}

FriendGhost@ FindGhost(const string &in id) {
    for (uint i = 0; i < ghosts.length(); i++) {
        if (ghosts[i].id == id) return ghosts[i];
    }
    return null;
}

FriendGhost@ EnsureGhost(const string &in id) {
    FriendGhost@ g = FindGhost(id);
    if (g is null) {
        @g = FriendGhost();
        g.id = id;
        g.name = id;
        g.color = MemberColorIndex(id);
        ghosts.insertLast(g);
    }
    return g;
}

void ResetGhostVisual(FriendGhost@ g) {
    if (g is null) return;
    if (g.ballId != 0) { Draw::Remove(g.ballId); g.ballId = 0; }
    if (g.trailId != 0) { Draw::Remove(g.trailId); g.trailId = 0; }
    g.trail.resize(0);
    g.hasPos = false;
    g.showing = false;
    g.lastRecv = -100;
    g.segStart = -100;
    g.trackHash = "";
    g.errNonce = "";
    g.errText = "";
    g.bestTime = 0;
    g.elapsed = 0;
    g.roundStatus = 0;
    g.ballLook = "";
    g.ballIsLive = false;
    g.labelHidden = false;
}

void ClearGhosts() {
    for (uint i = 0; i < ghosts.length(); i++) {
        FriendGhost@ g = ghosts[i];
        if (g.ballId != 0) Draw::Remove(g.ballId);
        if (g.trailId != 0) Draw::Remove(g.trailId);
    }
    ghosts.resize(0);
    for (uint i = 0; i < labelWindows.length(); i++) {
        if (labelWindows[i] !is null && labelWindows[i].visible) labelWindows[i].visible = false;
    }
}

void RemoveGhostAt(int index) {
    if (index < 0 || uint(index) >= ghosts.length()) return;
    FriendGhost@ g = ghosts[index];
    if (g.ballId != 0) Draw::Remove(g.ballId);
    if (g.trailId != 0) Draw::Remove(g.trailId);
    ghosts.removeAt(index);
}

void HideGhostShapes(FriendGhost@ g) {
    if (g is null) return;
    if (!g.showing) return;
    if (g.ballId != 0) Draw::Show(g.ballId, false);
    if (g.trailId != 0) Draw::Show(g.trailId, false);
    g.showing = false;
}

void ClearGhostTrails() {
    for (uint i = 0; i < ghosts.length(); i++) {
        FriendGhost@ g = ghosts[i];
        if (g.trailId != 0) { Draw::Remove(g.trailId); g.trailId = 0; }
        g.trail.resize(0);
        g.lastTrail = -100;
    }
}

// Trails are a local view setting (each player's own F7 window), remembered across launches.
void SetShowTrails(bool on) {
    showTrails = on;
    Storage::Set("trailsOn", on ? "true" : "false");
    if (!on) ClearGhostTrails();
    trailToggleLabel = on ? "Trails: On" : "Trails: Off";
    if (trailToggleButton !is null) {
        trailToggleButton.label = trailToggleLabel;
        if (on) Highlight(trailToggleButton);
        else Secondary(trailToggleButton);
    }
    Log::Info("BALLASTLIVE trails " + (on ? "on" : "off"));
}

void GhostPos(FriendGhost@ g, double now, double &out x, double &out y, double &out z) {
    double dur = g.segDur > 0.01 ? g.segDur : 0.01;
    double f = (now - g.segStart) / dur;
    double extra = 0;
    if (f > 1.0) {
        extra = now - (g.segStart + dur);
        if (extra > 0.12) extra = 0.12;
        if (extra < 0) extra = 0;
        f = 1.0;
    }
    if (f < 0) f = 0;
    x = g.prevX + (g.targetX - g.prevX) * f + g.velX * extra;
    y = g.prevY + (g.targetY - g.prevY) * f + g.velY * extra;
    z = g.prevZ + (g.targetZ - g.prevZ) * f + g.velZ * extra;
}

bool SendRaw(const string &in message) {
    double now = Host::Time();
    if (now - lastSendAt < MIN_SEND_GAP) return false;
    lastSendAt = now;
    return Together::SendPluginMessage(message);
}

void SendErr(const string &in nonce, const string &in reason) {
    if (!InLobby() || nonce == "") return;
    string safe = Shorten(Trim(reason), 60);
    if (safe == "") safe = "error";
    SendRaw(LOBBY_MARK + "|E|" + nonce + "|" + safe);
}

// Our own ball look (what the game shows others: profile skin, accessory, basic-ball prefs), packed for the lobby.
void RefreshMyLook() {
    myLook = Ghosts::MyLook();
    myLookMsg = "";
    if (myLook != "") {
        string packed = Data::Pack(myLook);
        if (packed != "" && LOBBY_MARK.length() + 4 + packed.length() <= 760) myLookMsg = LOBBY_MARK + "|L|" + packed;
    }
    lookNeedSend = myLookMsg != "";
    Log::Info("BALLASTLIVE my look: " + int(myLook.length()) + " bytes, message " + int(myLookMsg.length()) + " bytes");
}

void PumpLook(double now) {
    if (!InLobby()) return;
    if (myLookMsg == "" && now - lastLookTry > 2.0) {
        lastLookTry = now;
        RefreshMyLook();
    }
    if (myLookMsg == "") return;
    if (!lookNeedSend && now - lastLookBroadcast <= LOOK_RESEND_SECONDS) return;
    if (SendRaw(myLookMsg)) {
        lastLookBroadcast = now;
        lookNeedSend = false;
    }
}

string ActiveMode() {
    if (Hosting()) return hostMode;
    string m = Together::LobbyData("fg_mode");
    return m == "" ? MODE_CASUAL : m;
}

int ActiveLimit() {
    int v = 0;
    if (Hosting()) v = hostLimit;
    else v = int(parseInt(Together::LobbyData("fg_limit")));
    if (v < 10 || v > 3600) v = 300;
    return v;
}

int ActiveRounds() {
    int v = 0;
    if (Hosting()) v = hostRounds;
    else v = int(parseInt(Together::LobbyData("fg_rounds")));
    if (v < 1 || v > 20) v = 5;
    return v;
}

string MatchState() {
    if (Hosting()) return hostMatch;
    string m = Together::LobbyData("fg_match");
    return m == "" ? "idle" : m;
}

int ActiveRound() {
    if (Hosting()) return hostRound;
    int r = int(parseInt(Together::LobbyData("fg_round")));
    return r < 0 ? 0 : r;
}

string VoteNonce() {
    if (Hosting()) return hostVote;
    return Together::LobbyData("fg_vote");
}

bool Voting() { return VoteNonce() != ""; }

int CandCount() {
    if (Hosting()) return hostCandCount;
    int n = int(parseInt(Together::LobbyData("fg_candn")));
    if (n < 0 || n > 3) n = 0;
    return n;
}

string CandKind(int i) {
    if (Hosting()) return i >= 0 && uint(i) < hostCandKind.length() ? hostCandKind[i] : "";
    return Together::LobbyData("fg_cand" + i + "_kind");
}

string CandId(int i) {
    if (Hosting()) return i >= 0 && uint(i) < hostCandId.length() ? hostCandId[i] : "";
    return Together::LobbyData("fg_cand" + i + "_id");
}

string CandName(int i) {
    if (Hosting()) return i >= 0 && uint(i) < hostCandName.length() ? hostCandName[i] : "";
    return Together::LobbyData("fg_cand" + i + "_name");
}

int VoteCount(int i) {
    if (Hosting()) return i >= 0 && uint(i) < hostVoteCounts.length() ? hostVoteCounts[i] : 0;
    int n = int(parseInt(Together::LobbyData("fg_vc" + i)));
    return n < 0 ? 0 : n;
}

void EnsureOfficial() {
    if (officialLoaded) return;
    array<string>@ list = Tracks::Official();
    if (list is null) return;
    officialIds.resize(0);
    for (uint i = 0; i < list.length(); i++) {
        if (list[i] != "") officialIds.insertLast(list[i]);
    }
    officialLoaded = officialIds.length() > 0;
}

string OfficialLabel(const string &in id) {
    string t = Tracks::Title(id);
    if (t == "") t = id;
    string group = Tracks::Group(id);
    if (group != "") t += " [" + group + "]";
    return t;
}

void PublishTrack() {
    if (!Hosting()) return;
    Together::SetLobbyData("ct", "1");
    Together::SetLobbyData("addr", Together::OwnAddress());
    Together::SetLobbyData("vis", "code");
    Together::SetLobbyData("fg", "1");
    Together::SetLobbyData("fg_v", VERSION);
    Together::SetLobbyData("fg_host", Together::OwnName());
    Together::SetLobbyData("fg_kind", selKind);
    Together::SetLobbyData("fg_id", selId);
    Together::SetLobbyData("fg_name", selName);
}

void PublishRules() {
    if (!Hosting()) return;
    Together::SetLobbyData("fg_mode", hostMode);
    Together::SetLobbyData("fg_limit", "" + hostLimit);
    Together::SetLobbyData("fg_rounds", "" + hostRounds);
}

void PublishMatch() {
    if (!Hosting()) return;
    Together::SetLobbyData("fg_match", hostMatch);
    Together::SetLobbyData("fg_round", "" + hostRound);
}

void PublishVote() {
    if (!Hosting()) return;
    Together::SetLobbyData("fg_vote", hostVote);
    Together::SetLobbyData("fg_candn", "" + hostCandCount);
    for (int i = 0; i < 3; i++) {
        if (i < hostCandCount && uint(i) < hostCandKind.length()) {
            Together::SetLobbyData("fg_cand" + i + "_kind", hostCandKind[i]);
            Together::SetLobbyData("fg_cand" + i + "_id", hostCandId[i]);
            Together::SetLobbyData("fg_cand" + i + "_name", hostCandName[i]);
        } else {
            Together::SetLobbyData("fg_cand" + i + "_kind", "");
            Together::SetLobbyData("fg_cand" + i + "_id", "");
            Together::SetLobbyData("fg_cand" + i + "_name", "");
        }
        int count = i < int(hostVoteCounts.length()) ? hostVoteCounts[i] : 0;
        Together::SetLobbyData("fg_vc" + i, "" + count);
    }
}

void PublishPhase(const string &in phase, const string &in nonce) {
    hostPhase = phase;
    hostNonce = nonce;
    phaseSeenAt = Host::Time();
    if (!Hosting()) return;
    Together::SetLobbyData("fg_phase", phase);
    Together::SetLobbyData("fg_nonce", nonce);
}

void SetHostMatch(const string &in state) {
    hostMatch = state;
    if (Hosting()) Together::SetLobbyData("fg_match", state);
    Log::Info("BALLASTLIVE host match -> " + state);
}

void EnsureHostData() {
    if (!Hosting()) return;
    string me = Together::OwnId();
    if (publishedBy == me) return;
    if (Together::LobbyData("fg") == "1") {
        string k = Together::LobbyData("fg_kind");
        string i = Together::LobbyData("fg_id");
        string n = Together::LobbyData("fg_name");
        if (i != "") { selKind = k; selId = i; selName = n == "" ? i : n; }
        string m = Together::LobbyData("fg_mode");
        hostMode = (m == MODE_COMPETITIVE || m == MODE_ELIMINATION) ? m : MODE_CASUAL;
        int lim = int(parseInt(Together::LobbyData("fg_limit")));
        hostLimit = (lim >= 10 && lim <= 3600) ? lim : 300;
        int rnd = int(parseInt(Together::LobbyData("fg_rounds")));
        hostRounds = (rnd >= 1 && rnd <= 20) ? rnd : 5;
        hostRound = 0;
        hostElimRoundDone = false;
        hostMatch = "idle";
        hostVote = "";
        hostCandCount = 0;
        hostVoteCounts.resize(3);
        for (uint i2 = 0; i2 < 3; i2++) hostVoteCounts[i2] = 0;
        if (selId == "") {
            EnsureOfficial();
            if (officialIds.length() > 0) {
                selKind = "official";
                selId = officialIds[0];
                selName = OfficialLabel(selId);
            }
        }
        hostPhase = Together::LobbyData("fg_phase");
        if (hostPhase != "lobby") hostPhase = "lobby";
        hostNonce = "";
        PublishTrack();
        PublishRules();
        PublishMatch();
        PublishVote();
        PublishPhase("lobby", "");
    } else {
        hostMode = MODE_CASUAL;
        hostLimit = 300;
        hostRounds = 5;
        hostMatch = "idle";
        hostRound = 0;
        hostElimRoundDone = false;
        hostVote = "";
        hostCandCount = 0;
        hostVoteCounts.resize(3);
        for (uint i2 = 0; i2 < 3; i2++) hostVoteCounts[i2] = 0;
        if (selId == "") {
            EnsureOfficial();
            if (officialIds.length() > 0) {
                selKind = "official";
                selId = officialIds[0];
                selName = OfficialLabel(selId);
            }
        }
        PublishTrack();
        PublishRules();
        PublishMatch();
        PublishVote();
        PublishPhase("lobby", "");
    }
    publishedBy = me;
    Log::Info("BALLASTLIVE hosting lobby " + Together::LobbyId());
}

void SyncMembers(double now) {
    if (!InLobby()) {
        memberIds.resize(0);
        memberNames.resize(0);
        lobbyMemberCount = 0;
        return;
    }
    if (now - lastMembersSync < 0.25 && memberIds.length() > 0) return;
    lastMembersSync = now;
    array<string>@ ids = Together::LobbyMemberIds();
    array<string>@ names = Together::LobbyMembers();
    memberIds.resize(0);
    memberNames.resize(0);
    if (ids is null) { lobbyMemberCount = 0; return; }
    lobbyMemberCount = int(ids.length());
    colorOrder.resize(0);
    for (uint i = 0; i < ids.length(); i++) colorOrder.insertLast(ids[i]);
    colorOrder.sortAsc();
    string me = Together::OwnId();
    for (uint i = 0; i < ids.length(); i++) {
        string id = ids[i];
        string name = (names !is null && i < names.length()) ? names[i] : "";
        if (name == "") name = id;
        memberIds.insertLast(id);
        memberNames.insertLast(name);
        if (id == me) continue;
        bool isNewFriend = FindGhost(id) is null;
        FriendGhost@ g = EnsureGhost(id);
        if (isNewFriend) lookNeedSend = true;        // someone new: send our look so they see our real ball
        if (g.name != name) { g.name = name; g.nameWidth = -1; }
        int newColor = MemberColorIndex(id);
        if (g.color != newColor) {
            g.color = newColor;
            if (g.trailId != 0) { Draw::Remove(g.trailId); g.trailId = 0; }
            g.lastTrail = -100;
        }
    }
    for (int j = int(ghosts.length()) - 1; j >= 0; j--) {
        bool present = false;
        for (uint i = 0; i < ids.length(); i++) {
            if (ids[i] == ghosts[j].id) { present = true; break; }
        }
        if (!present) RemoveGhostAt(j);
    }
    rosterChanged = true;
}


void LoadInstalledList() {
    installedIds.resize(0);
    installedTitles.resize(0);
    string text = Plugins::ReadFile("workshop_installed.txt");
    if (text == "") { workshopListDirty = false; return; }
    array<string>@ lines = text.split("\n");
    for (uint i = 0; i < lines.length(); i++) {
        string line = Trim(lines[i]);
        if (line == "") continue;
        int tab = line.findFirst("\t");
        if (tab <= 0) continue;
        string id = Trim(line.substr(0, tab));
        string title = Trim(line.substr(tab + 1));
        if (id == "" || id.findFirstNotOf("0123456789") >= 0) continue;
        if (title == "") title = "Workshop " + id;
        installedIds.insertLast(id);
        installedTitles.insertLast(title);
    }
    workshopListDirty = false;
}

string FallbackListName(int idx) {
    if (idx == 0) return "subscribed";
    if (idx == 1) return "played";
    return "favorited";
}

void StartSteamQuery(const string &in list, int page) {
    steamListName = list;
    steamPage = page < 1 ? 1 : page;
    usingSteamList = true;
    steamIds.resize(0);
    steamTitles.resize(0);
    steamTotal = 0;
    steamPages = 1;
    steamQuery = Workshop::FindList(list, "", "title", steamPage);
    if (steamQuery < 0) {
        if (fallbackIndex < 2) {
            fallbackIndex++;
            StartSteamQuery(FallbackListName(fallbackIndex), 1);
        }
    }
}

void StartSteamFallback() {
    fallbackIndex = 0;
    StartSteamQuery(FallbackListName(fallbackIndex), 1);
}

void ClearPickerButtons() {
    pickerButtons.resize(0);
    pickerIds.resize(0);
    pickerTitles.resize(0);
}

void BuildWorkshopList() {
    ClearPickerButtons();
    workshopWindow.ClearView(workshopView);
    workshopWindow.ShowView(workshopView);
    if (usingSteamList && steamQuery >= 0) {
        workshopWindow.AddText("Loading Steam workshop maps...", 15);
        workshopWindow.NewRow();
        workshopPageText.text = "Loading...";
        workshopPrevButton.visible = false;
        workshopNextButton.visible = false;
        return;
    }
    string q = "";
    if (!usingSteamList) {
        q = Lower(Trim(workshopSearchInput.typed));
        viewIds.resize(0);
        viewTitles.resize(0);
        for (uint i = 0; i < installedIds.length(); i++) {
            if (q == "" || Lower(installedTitles[i]).findFirst(q) >= 0) {
                viewIds.insertLast(installedIds[i]);
                viewTitles.insertLast(installedTitles[i]);
            }
        }
    }
    int total = usingSteamList ? steamTotal : int(viewIds.length());
    int pages = usingSteamList ? steamPages : (total + WORKSHOP_PAGE_SIZE - 1) / WORKSHOP_PAGE_SIZE;
    if (pages < 1) pages = 1;
    int page = usingSteamList ? steamPage - 1 : workshopPage;
    if (page < 0) page = 0;
    if (page >= pages) page = pages - 1;
    if (usingSteamList) steamPage = page + 1;
    else workshopPage = page;

    int count = usingSteamList ? int(steamIds.length()) : int(viewIds.length());
    if (count == 0 && total == 0) {
        if (usingSteamList)
            workshopWindow.AddText("No Steam workshop lists were found.\nSubscribe to workshop maps on Steam, then press Refresh.", 15);
        else if (q != "")
            workshopWindow.AddText("No installed workshop maps match your search.", 15);
        else
            workshopWindow.AddText("No workshop maps found.\nSubscribe to workshop maps on Steam, then press Refresh.", 15);
        workshopWindow.NewRow();
        workshopPageText.text = "0 maps";
        workshopPrevButton.visible = false;
        workshopNextButton.visible = false;
        return;
    }

    int start = 0;
    int end = count;
    if (!usingSteamList) {
        start = workshopPage * WORKSHOP_PAGE_SIZE;
        end = start + WORKSHOP_PAGE_SIZE;
        if (end > count) end = count;
        if (start > count) start = count;
    }
    for (int i = start; i < end; i++) {
        string id = usingSteamList ? steamIds[i] : viewIds[i];
        string title = usingSteamList ? steamTitles[i] : viewTitles[i];
        UI::Button@ b = workshopWindow.AddButton(Shorten(title, 64));
        pickerButtons.insertLast(b);
        pickerIds.insertLast(id);
        pickerTitles.insertLast(title);
        workshopWindow.NewRow();
    }
    if (workshopDetailsQuery >= 0) { Workshop::Forget(workshopDetailsQuery); workshopDetailsQuery = -1; }
    if (!usingSteamList && pickerIds.length() > 0) {
        array<string> detailIds;
        for (uint i = 0; i < pickerIds.length(); i++) detailIds.insertLast(pickerIds[i]);
        workshopDetailsQuery = Workshop::FindIds(detailIds);
    }
    workshopPreviewKey = "";
    workshopPreviewPath = "";
    string pageLabel = "Page " + (page + 1) + " / " + pages + "  (" + total + " maps)";
    if (usingSteamList) pageLabel += "  [Steam " + steamListName + "]";
    else if (Trim(workshopSearchInput.typed) != "") pageLabel += "  [filtered]";
    workshopPageText.text = pageLabel;
    workshopPrevButton.visible = page > 0;
    workshopNextButton.visible = page + 1 < pages;
}

void OpenWorkshopPicker() {
    if (!Hosting()) return;
    LoadInstalledList();
    workshopPage = 0;
    usingSteamList = false;
    fallbackIndex = 0;
    steamQuery = -1;
    lastWorkshopSearch = "";
    workshopPreviewKey = "";
    workshopPreviewPath = "";
    workshopWindow.visible = true;
    if (installedIds.length() == 0) StartSteamFallback();
    BuildWorkshopList();
}

void CancelRandomNewSearch() {
    if (randomNewQuery >= 0) { Workshop::Forget(randomNewQuery); randomNewQuery = -1; }
    randomNewState = 0;
    randomNewPoolIds.resize(0);
    randomNewPoolTitles.resize(0);
    randomNewBlocked.resize(0);
    randomNewReplied.resize(0);
    randomNewWaitIds.resize(0);
    randomNewSendMsg = "";
    newMapQueryNonce = "";
    newMapQueryIds.resize(0);
}

void SelectOfficialNext() {
    CancelRandomNewSearch();
    if (!Hosting()) return;
    EnsureOfficial();
    if (officialIds.length() == 0) { Notice("No official tracks available yet."); return; }
    int idx = -1;
    if (selKind == "official") {
        for (uint i = 0; i < officialIds.length(); i++) {
            if (officialIds[i] == selId) { idx = int(i); break; }
        }
    }
    idx = (idx + 1) % int(officialIds.length());
    selKind = "official";
    selId = officialIds[idx];
    selName = OfficialLabel(selId);
    PublishTrack();
    Notice("Selected: " + selName);
}

void SelectWorkshop() {
    if (!Hosting()) return;
    string id = ParseWorkshopId(workshopInput.typed);
    if (id == "") { Notice("Enter a workshop id or workshop link."); return; }
    selKind = "workshop";
    selId = id;
    selName = "Workshop " + id;
    PublishTrack();
    pendingWorkshopId = id;
    array<string> ids;
    ids.insertLast(id);
    pendingWorkshopQuery = Workshop::FindIds(ids);
    if (pendingWorkshopQuery >= 0) Notice("Looking up workshop map...");
    else Notice("Selected workshop " + id);
}

void SelectWorkshopById(const string &in id, const string &in title) {
    if (!Hosting()) return;
    CancelRandomNewSearch();
    selKind = "workshop";
    selId = id;
    selName = title == "" ? ("Workshop " + id) : title;
    PublishTrack();
    Notice("Selected: " + selName);
}

void PlaylistAddSelected() {
    if (!Hosting()) return;
    if (selKind == "" || selId == "") { Notice("Pick a track first."); return; }
    for (uint i = 0; i < playlistId.length(); i++) {
        if (playlistKind[i] == selKind && playlistId[i] == selId) { Notice("Already in playlist."); return; }
    }
    playlistKind.insertLast(selKind);
    playlistId.insertLast(selId);
    playlistName.insertLast(selName);
    Notice("Added to playlist: " + selName + " (" + int(playlistId.length()) + " maps)");
}

void PlaylistClear() {
    playlistKind.resize(0);
    playlistId.resize(0);
    playlistName.resize(0);
    Notice("Playlist cleared.");
}

void PickRandomTrack() {
    if (!Hosting()) return;
    EnsureOfficial();
    int offN = int(officialIds.length());
    int wsN = int(randomWsIds.length());
    int total = offN + wsN;
    if (total <= 0) { Notice("No tracks available for Random Track."); return; }
    string seed = Together::OwnId() + "|" + formatFloat(Host::Time() * 1000.0, "", 0, 1) + "|" + total;
    string d = Data::Digest(seed).substr(0, 8);
    int r = 0;
    for (uint i = 0; i < d.length(); i++) {
        uint c = d[i];
        int v = c >= 97 ? int(c) - 87 : int(c) - 48;
        if (v < 0 || v > 15) v = 0;
        r = (r * 31 + v) % 1000003;
    }
    int idx = r % total;
    if (idx < offN) {
        selKind = "official";
        selId = officialIds[idx];
        selName = OfficialLabel(selId);
    } else {
        int wi = idx - offN;
        selKind = "workshop";
        selId = randomWsIds[wi];
        selName = randomWsTitles[wi];
    }
    PublishTrack();
    Notice("Random track: " + selName);
    Log::Info("BALLASTLIVE random track " + selKind + ":" + selId + " (" + selName + ") pool=" + total + " official=" + offN + " workshop=" + wsN);
}

void RequestRandomTrack() {
    if (!Hosting()) return;
    if (hostPhase == "loading" || Voting()) return;
    CancelRandomNewSearch();
    if (randomPoolState == 1) { Notice("Still loading workshop maps for Random Track..."); return; }
    if (randomPoolState == 2) { PickRandomTrack(); return; }
    randomPoolState = 1;
    randomQuery = Workshop::FindList("subscribed", "", "title", 1);
    if (randomQuery < 0) {
        randomQuery = -1;
        randomPoolState = 2;
        PickRandomTrack();
    } else {
        Notice("Loading workshop maps for Random Track...");
    }
}

bool HasId(const array<string> &in ids, const string &in id) {
    for (uint i = 0; i < ids.length(); i++) if (ids[i] == id) return true;
    return false;
}

string JoinIds(const array<string> &in ids) {
    string s = "";
    for (uint i = 0; i < ids.length(); i++) s += (i > 0 ? "," : "") + ids[i];
    return s;
}

void QueueNewMapReply() {
    if (Hosting() || newMapQueryNonce == "") return;
    array<string>@ fin = Workshop::Finished();
    string hit = "";
    for (uint i = 0; i < newMapQueryIds.length(); i++) {
        string id = newMapQueryIds[i];
        if (HasId(fin, id)) hit += (hit == "" ? "" : ",") + id;
    }
    if (hit == "") hit = "-";
    lastNewMapReplyNonce = newMapQueryNonce;
    pendingNewReply = LOBBY_MARK + "|NR|" + newMapQueryNonce + "|" + hit;
    nextNewReplyAt = Host::Time();
    Log::Info("BALLASTLIVE new-map reply " + newMapQueryNonce + " finished=" + int(fin.length()) + " hits=" + hit);
    newMapQueryNonce = "";
    newMapQueryIds.resize(0);
}

void HandleNewMapQuery(array<string>@ p, double now) {
    if (Hosting() || p.length() < 4) return;
    string nonce = p[2];
    if (nonce == "" || nonce == newMapQueryNonce || nonce == lastNewMapReplyNonce) return;
    newMapQueryNonce = nonce;
    newMapQueryIds.resize(0);
    array<string>@ parts = p[3].split(",");
    for (uint i = 0; i < parts.length(); i++) {
        if (parts[i] != "") newMapQueryIds.insertLast(parts[i]);
    }
    QueueNewMapReply();
}

void HandleNewMapReply(const string &in from, array<string>@ p) {
    if (!Hosting() || randomNewState != 2 || p.length() < 4 || p[2] != randomNewNonce) return;
    if (HasId(randomNewReplied, from)) return;
    randomNewReplied.insertLast(from);
    if (p[3] != "" && p[3] != "-") {
        array<string>@ parts = p[3].split(",");
        for (uint i = 0; i < parts.length(); i++) {
            if (parts[i] != "" && !HasId(randomNewBlocked, parts[i])) randomNewBlocked.insertLast(parts[i]);
        }
    }
    Log::Info("BALLASTLIVE new-map reply from " + from + " replied=" + int(randomNewReplied.length()) + "/" + int(randomNewWaitIds.length()) + " blocked=" + int(randomNewBlocked.length()));
}

void BeginRandomNewPage() {
    if (randomNewQuery >= 0) { Workshop::Forget(randomNewQuery); randomNewQuery = -1; }
    randomNewNonce = randomNewBaseNonce + "-" + randomNewPage;
    randomNewPoolIds.resize(0);
    randomNewPoolTitles.resize(0);
    randomNewBlocked.resize(0);
    randomNewReplied.resize(0);
    randomNewWaitIds.resize(0);
    randomNewSendMsg = "";
    randomNewGSends = 0;
    randomNewNextAt = 0;
    int q = Workshop::Find("", "new", randomNewPage);
    if (q < 0) {
        randomNewState = 0;
        Notice("Could not search workshop maps.");
        return;
    }
    randomNewQuery = q;
    randomNewState = 1;
    randomNewStartedAt = Host::Time();
    Log::Info("BALLASTLIVE random new search page=" + randomNewPage + " nonce=" + randomNewNonce);
}

void RequestRandomNewTrack() {
    if (!Hosting()) return;
    if (hostPhase == "loading" || Voting()) return;
    if (randomNewState != 0) { Notice("Still looking for a new map..."); return; }
    randomNewBaseNonce = Data::Digest(Together::OwnId() + "|" + formatFloat(Host::Time() * 1000.0, "", 0, 1) + "|newmap").substr(0, 10);
    randomNewPage = 1;
    myFinishedIds.resize(0);
    array<string>@ fin = Workshop::Finished();
    for (uint i = 0; i < fin.length(); i++) myFinishedIds.insertLast(fin[i]);
    Log::Info("BALLASTLIVE random new host finished=" + int(myFinishedIds.length()));
    Notice("Finding a map nobody in the lobby has finished...");
    BeginRandomNewPage();
}

void SelectRandomNewTrack() {
    for (uint i = 0; i < randomNewPoolIds.length(); i++) {
        string id = randomNewPoolIds[i];
        if (HasId(myFinishedIds, id) && !HasId(randomNewBlocked, id)) randomNewBlocked.insertLast(id);
    }
    array<string> availIds;
    array<string> availTitles;
    for (uint i = 0; i < randomNewPoolIds.length(); i++) {
        if (!HasId(randomNewBlocked, randomNewPoolIds[i])) {
            availIds.insertLast(randomNewPoolIds[i]);
            availTitles.insertLast(randomNewPoolTitles[i]);
        }
    }
    Log::Info("BALLASTLIVE random new page=" + randomNewPage + " pool=" + int(randomNewPoolIds.length()) + " blocked=" + int(randomNewBlocked.length()) + " available=" + int(availIds.length()));
    if (availIds.length() == 0) {
        if (randomNewPage < 4) {
            randomNewPage++;
            BeginRandomNewPage();
            return;
        }
        randomNewState = 0;
        Notice("Every map in the newest pool has been finished by someone in the lobby.");
        return;
    }
    string seed = Together::OwnId() + "|" + formatFloat(Host::Time() * 1000.0, "", 0, 1) + "|" + int(availIds.length());
    string d = Data::Digest(seed).substr(0, 8);
    int r = 0;
    for (uint i = 0; i < d.length(); i++) {
        uint c = d[i];
        int v = c >= 97 ? int(c) - 87 : int(c) - 48;
        if (v < 0 || v > 15) v = 0;
        r = (r * 31 + v) % 1000003;
    }
    int idx = r % int(availIds.length());
    selKind = "workshop";
    selId = availIds[idx];
    selName = availTitles[idx];
    PublishTrack();
    Notice("Random new map: " + selName + " (nobody in the lobby has finished it)");
    Log::Info("BALLASTLIVE random new track " + selId + " (" + selName + ") pool=" + int(randomNewPoolIds.length()) + " available=" + int(availIds.length()));
    randomNewState = 0;
}

void UpdateRandomNew(double now) {
    if (pendingNewReply != "" && now >= nextNewReplyAt) {
        if (SendRaw(pendingNewReply)) {
            pendingNewReply = "";
        } else {
            nextNewReplyAt = now + 0.15;
        }
    }
    if (!Hosting() || randomNewState == 0) return;
    if (randomNewQuery >= 0) {
        string st = Workshop::State(randomNewQuery);
        if (st == "done") {
            int q = randomNewQuery;
            randomNewQuery = -1;
            int cnt = Workshop::Count(q);
            for (int i = 0; i < cnt; i++) {
                string id = Workshop::Id(q, i);
                string t = id != "" ? Workshop::Title(id) : "";
                if (id == "" || t == "") continue;
                randomNewPoolIds.insertLast(id);
                randomNewPoolTitles.insertLast(t);
            }
            Workshop::Forget(q);
            if (randomNewPoolIds.length() == 0) {
                if (randomNewPage < 4) { randomNewPage++; BeginRandomNewPage(); return; }
                randomNewState = 0;
                Notice("No workshop maps found.");
                return;
            }
            randomNewSendMsg = LOBBY_MARK + "|NQ|" + randomNewNonce + "|" + JoinIds(randomNewPoolIds);
            randomNewGSends = 0;
            randomNewNextAt = now;
            randomNewStartedAt = now;
            randomNewReplied.resize(0);
            randomNewBlocked.resize(0);
            randomNewWaitIds.resize(0);
            for (uint i = 0; i < memberIds.length(); i++) {
                if (memberIds[i] != Together::OwnId()) randomNewWaitIds.insertLast(memberIds[i]);
            }
            randomNewState = 2;
            Log::Info("BALLASTLIVE random new pool page=" + randomNewPage + " maps=" + int(randomNewPoolIds.length()) + " waiting=" + int(randomNewWaitIds.length()));
        } else if (st.findFirst("error") == 0) {
            Workshop::Forget(randomNewQuery);
            randomNewQuery = -1;
            if (randomNewPage < 4) { randomNewPage++; BeginRandomNewPage(); return; }
            randomNewState = 0;
            Notice("Could not search workshop maps.");
        }
        return;
    }
    if (randomNewState == 2) {
        double elapsed = now - randomNewStartedAt;
        if (randomNewGSends < 3 && now >= randomNewNextAt && elapsed < 2.0) {
            if (SendRaw(randomNewSendMsg)) {
                randomNewGSends++;
                randomNewNextAt = now + 0.7;
            } else {
                randomNewNextAt = now + 0.14;
            }
        }
        bool allReplied = true;
        for (uint i = 0; i < randomNewWaitIds.length(); i++) {
            if (!HasId(randomNewReplied, randomNewWaitIds[i])) { allReplied = false; break; }
        }
        if (!allReplied && elapsed <= 10.0) return;
        if (!allReplied) Log::Warn("BALLASTLIVE random new: timed out waiting for " + int(randomNewWaitIds.length() - randomNewReplied.length()) + " player(s)");
        SelectRandomNewTrack();
    }
}

bool BeginOpenTrack(const string &in kind, const string &in id) {
    openingMapNumber = Host::MapNumber();
    if (kind == "official") {
        if (id == "") return false;
        if (!Tracks::Open(id)) { Notice("Could not open track: " + id); return false; }
        return true;
    }
    if (kind == "workshop") {
        if (id == "") return false;
        if (!Tracks::OpenWorkshop(id)) { Notice("Could not open workshop " + id + ": " + Tracks::OpenState()); return false; }
        return true;
    }
    Notice("Unknown track kind: " + kind);
    return false;
}

void ResetBlobs() {
    blobs.resize(0);
    sendingBlob = false;
    sendPacked = "";
    sendDigest = "";
    sendTotal = 0;
    sendOffset = 0;
    sendHeaderSent = false;
    sendEndSent = false;
    lastBlobSendAt = -100;
}

ReplayBlob@ FindBlob(const string &in id) {
    for (uint i = 0; i < blobs.length(); i++) if (blobs[i].id == id) return blobs[i];
    return null;
}

ReplayBlob@ EnsureBlob(const string &in id) {
    ReplayBlob@ b = FindBlob(id);
    if (b is null) {
        @b = ReplayBlob();
        b.id = id;
        blobs.insertLast(b);
    }
    return b;
}

void StartSendingOwnBlob() {
    blobStartedThisMatch = true;
    sendingBlob = false;
    sendPacked = "";
    sendDigest = "";
    sendTotal = 0;
    sendOffset = 0;
    sendHeaderSent = false;
    sendEndSent = false;
    lastBlobSendAt = -100;
    if (bestReplay == "") return;
    sendPacked = Data::Pack(bestReplay);
    if (sendPacked == "") return;
    sendDigest = Data::Digest(bestReplay);
    sendTotal = int(sendPacked.length());
    if (sendTotal <= 0 || sendTotal > MAX_BLOB) { sendPacked = ""; return; }
    sendingBlob = true;
}

void PumpBlob(double now) {
    if (!sendingBlob || !InLobby()) return;
    if (now - lastBlobSendAt < 0.13) return;
    if (!sendHeaderSent) {
        string header = LOBBY_MARK + "|B|" + sendTotal + "|" + sendDigest;
        if (SendRaw(header)) { sendHeaderSent = true; lastBlobSendAt = now; }
        return;
    }
    if (sendOffset < sendTotal) {
        int n = sendTotal - sendOffset;
        if (n > 600) n = 600;
        string chunk = sendPacked.substr(sendOffset, n);
        string msg = LOBBY_MARK + "|C|" + sendOffset + "|" + chunk;
        if (SendRaw(msg)) { sendOffset += n; lastBlobSendAt = now; }
        return;
    }
    if (!sendEndSent) {
        string endMsg = LOBBY_MARK + "|Z|" + sendDigest;
        if (SendRaw(endMsg)) { sendEndSent = true; sendingBlob = false; lastBlobSendAt = now; }
    }
}

bool BlobDone(const string &in id) {
    if (id == Together::OwnId()) return bestReplay != "";
    ReplayBlob@ b = FindBlob(id);
    return b !is null && b.done;
}

string BlobJson(const string &in id) {
    if (id == Together::OwnId()) return bestReplay;
    ReplayBlob@ b = FindBlob(id);
    return (b !is null && b.done) ? b.json : "";
}

double BestFor(const string &in id) {
    if (id == Together::OwnId()) return localBest > 0 ? localBest : 0;
    FriendGhost@ g = FindGhost(id);
    if (g is null || g.bestTime <= 0) return 0;
    return g.bestTime;
}

int StatusFor(const string &in id) {
    if (id == Together::OwnId()) return localRoundStatus;
    FriendGhost@ g = FindGhost(id);
    return g is null ? 0 : g.roundStatus;
}

int BlobsExpected() {
    int n = 0;
    for (uint i = 0; i < memberIds.length(); i++) if (BestFor(memberIds[i]) > 0) n++;
    return n;
}

int BlobsReady() {
    int n = 0;
    for (uint i = 0; i < memberIds.length(); i++) {
        string id = memberIds[i];
        if (BestFor(id) > 0 && BlobDone(id)) n++;
    }
    return n;
}

bool AllBlobsReady() {
    int expected = BlobsExpected();
    return expected > 0 && BlobsReady() >= expected;
}

void StopReplay() {
    for (uint i = 0; i < replayBallIds.length(); i++) Draw::Remove(replayBallIds[i]);
    replayBallIds.resize(0);
    replayActive = false;
    replayStartedAt = -100;
    replayMaxDur = 0;
}

void StartReplay(double now) {
    StopReplay();
    for (uint i = 0; i < memberIds.length(); i++) {
        string id = memberIds[i];
        string json = BlobJson(id);
        if (json == "") continue;
        int b = Ghosts::ReplayBall(json, true);
        if (b == 0) continue;
        replayBallIds.insertLast(b);
        double d = Ghosts::ReplayTime(b);
        if (d > replayMaxDur) replayMaxDur = d;
    }
    replayActive = replayBallIds.length() > 0;
    replayStartedAt = now;
    Log::Info("BALLASTLIVE replay started balls=" + int(replayBallIds.length()) + " duration=" + formatFloat(replayMaxDur, "", 0, 2));
}

void UpdateReplay(double now) {
    if (!replayActive) return;
    if (MatchState() != "replay") { StopReplay(); return; }
    double t = now - replayStartedAt;
    if (t < 0) t = 0;
    for (uint i = 0; i < replayBallIds.length(); i++) Ghosts::PlaceReplayBall(replayBallIds[i], t);
}


// --- Synchronized start (Competitive / Elimination) ------------------------------------------------
// Eliminated players in Elimination are forced spectators for the rest of the match: no Ready, no Play.
bool LocalElimSpectator() {
    return ActiveMode() == MODE_ELIMINATION && localElimOut;
}

bool MemberEliminated(const string &in id) {
    if (ActiveMode() != MODE_ELIMINATION) return false;
    if (id == Together::OwnId()) return localElimOut;
    FriendGhost@ g = FindGhost(id);
    return g !is null && g.elimOut;
}

int NeededReadyCount() {
    int n = 0;
    for (uint i = 0; i < memberIds.length(); i++) if (!MemberEliminated(memberIds[i])) n++;
    return n;
}

// OUT players are turned into pure spectators for the rest of an Elimination match: their own ball is hidden (it
// never comes back onto the map each round) and the host keeps them in the game's own free camera (the T inspect
// mode), so they watch the remaining racers by flying around. Turned off when the match ends or the lobby is left.
void ApplyElimSpectator(bool on) {
    if (elimSpectateOn == on) return;
    elimSpectateOn = on;
    if (on) {
        ReleaseSpectatorCamera();
        Race::HideBall(true);
        Race::ForceFreeCam(true);
        Log::Info("BALLASTLIVE eliminated spectator on (ball hidden, free camera)");
    } else {
        Race::ForceFreeCam(false);
        Race::HideBall(false);
        Log::Info("BALLASTLIVE eliminated spectator off");
    }
}

void UpdateElimSpectator() {
    // Kept on through a round's map loading too, so the new round's ball is hidden as soon as it appears.
    bool want = InLobby() && ActiveMode() == MODE_ELIMINATION && localElimOut && MatchState() != "idle" &&
                (localPhase == PHASE_PLAYING || localPhase == PHASE_LOADING);
    ApplyElimSpectator(want);
}

void ResetSyncState() {
    hostReadyIds.resize(0);
    publishedReady = "";
    publishedNeed = -1;
    hostSyncActive = false;
    hostGoAt = -1;
    hostGSends = 0;
    hostGNextAt = -1;
    localReady = false;
    pendingReadyMsg = "";
    syncArmed = false;
    syncReqOk = false;
    syncGoAt = -1;
    syncGiveUpAt = -1;
    syncSawGoAt = -1;
    syncHandledGo = "";
    syncNonce = "";
    holdReleasedForRound = false;
    if (holdStartActive) { Race::HoldStart(false); holdStartActive = false; }
    if (Hosting()) {
        Together::SetLobbyData("fg_ready", "");
        Together::SetLobbyData("fg_go", "");
        Together::SetLobbyData("fg_need", "");
    }
}

void PublishHostReady() {
    if (!Hosting()) return;
    string s = "";
    for (uint i = 0; i < hostReadyIds.length(); i++) s += (i > 0 ? "," : "") + hostReadyIds[i];
    if (s != publishedReady) {
        publishedReady = s;
        Together::SetLobbyData("fg_ready", s);
    }
    int need = NeededReadyCount();
    if (need != publishedNeed) {
        publishedNeed = need;
        Together::SetLobbyData("fg_need", "" + need);
    }
}

bool HostIsReady(const string &in id) {
    for (uint i = 0; i < hostReadyIds.length(); i++) if (hostReadyIds[i] == id) return true;
    return false;
}

bool HostAllReady() {
    if (memberIds.length() == 0) return false;
    for (uint i = 0; i < memberIds.length(); i++) {
        if (MemberEliminated(memberIds[i])) continue;        // OUT players spectate; they don't ready up
        if (!HostIsReady(memberIds[i])) return false;
    }
    return true;
}

void HostMarkReady(const string &in id) {
    if (!Hosting() || hostSyncActive || hostMatch != "pending") return;
    if (MemberEliminated(id)) return;
    if (HostIsReady(id)) return;
    hostReadyIds.insertLast(id);
    PublishHostReady();
    Log::Info("BALLASTLIVE ready " + id + " (" + int(hostReadyIds.length()) + "/" + NeededReadyCount() + ")");
}

void ArmSyncStart(double at) {
    if (LocalElimSpectator()) {
        // Forced spectator: never Play for them again this match.
        syncArmed = false;
        Log::Info("BALLASTLIVE sync start skipped (OUT - spectating)");
        return;
    }
    syncArmed = true;
    syncReqOk = false;
    syncGoAt = at;
    syncGiveUpAt = at + 20.0;
    syncSawGoAt = -1;
    Log::Info("BALLASTLIVE sync start armed in " + formatFloat(at - Host::Time(), "", 0, 2) + "s");
}

void HostBeginSyncStart() {
    if (!Hosting() || hostMode == MODE_CASUAL || hostMatch != "pending" || hostSyncActive) return;
    hostSyncActive = true;
    hostGoAt = Host::Time() + SYNC_LEAD;
    hostGSends = 0;
    hostGNextAt = Host::Time();
    Together::SetLobbyData("fg_go", hostNonce);
    ArmSyncStart(hostGoAt);
    Notice("Starting in 3...");
    Log::Info("BALLASTLIVE host sync start nonce=" + hostNonce + " ready=" + int(hostReadyIds.length()) + "/" + NeededReadyCount());
}

void MarkLocalReady() {
    if (!InLobby() || ActiveMode() == MODE_CASUAL || MatchState() != "pending" || localReady || syncArmed || LocalElimSpectator()) return;
    localReady = true;
    if (Hosting()) HostMarkReady(Together::OwnId());
    else {
        string nonce = Together::LobbyData("fg_nonce");
        if (nonce != "") pendingReadyMsg = LOBBY_MARK + "|R|" + nonce;
    }
}

int ReadyCount() {
    if (Hosting()) return int(hostReadyIds.length());
    string s = Together::LobbyData("fg_ready");
    if (s == "") return 0;
    int n = 1;
    for (uint i = 0; i < s.length(); i++) if (s[i] == 44) n++;
    return n;
}

int ReadyTotal() {
    if (Hosting()) return NeededReadyCount();
    string need = Together::LobbyData("fg_need");
    if (need != "") return int(parseInt(need));
    int n = int(memberIds.length());
    if (n <= 0) n = lobbyMemberCount;
    return n;
}

bool LocalIsReady() {
    if (localReady) return true;
    if (!Hosting()) {
        string s = "," + Together::LobbyData("fg_ready") + ",";
        return s.findFirst("," + Together::OwnId() + ",") >= 0;
    }
    return HostIsReady(Together::OwnId());
}

void UpdateSync(double now) {
    if (!InLobby()) {
        if (holdStartActive) { Race::HoldStart(false); holdStartActive = false; }
        return;
    }
    if (ActiveMode() == MODE_ELIMINATION && MatchState() == "idle") {
        // Back in the lobby after an Elimination match: nobody is OUT any more.
        localElimOut = false;
        if (localRoundStatus == 2) localRoundStatus = 0;
    }
    string curNonce = Hosting() ? hostNonce : Together::LobbyData("fg_nonce");
    if (curNonce != syncNonce) {
        // A new round / map: ready states and the synchronized start belong to the old round.
        if (Hosting()) {
            hostReadyIds.resize(0);
            publishedReady = "";
            publishedNeed = -1;
            PublishHostReady();
            Together::SetLobbyData("fg_go", "");
        }
        hostSyncActive = false;
        hostGoAt = -1;
        hostGSends = 0;
        hostGNextAt = -1;
        localReady = false;
        pendingReadyMsg = "";
        syncArmed = false;
        syncReqOk = false;
        syncGiveUpAt = -1;
        syncSawGoAt = -1;
        syncHandledGo = "";
        holdReleasedForRound = false;
        syncNonce = curNonce;
    }
    if (!Hosting() && pendingReadyMsg != "") {
        if (SendRaw(pendingReadyMsg)) pendingReadyMsg = "";
    }
    bool nonCasual = ActiveMode() != MODE_CASUAL;
    bool pending = MatchState() == "pending";
    if (!pending) hostSyncActive = false;
    if (Hosting() && pending && nonCasual) {
        // Drop ready flags of players who left (or are OUT spectators this match).
        bool changed = false;
        for (int i = int(hostReadyIds.length()) - 1; i >= 0; i--) {
            bool found = false;
            for (uint j = 0; j < memberIds.length(); j++) if (memberIds[j] == hostReadyIds[i]) { found = true; break; }
            if (!found || MemberEliminated(hostReadyIds[i])) { hostReadyIds.removeAt(i); changed = true; }
        }
        if (changed) publishedReady = "";
        PublishHostReady();
        if (!hostSyncActive) {
            if (HostAllReady()) HostBeginSyncStart();
        } else if (hostGSends < 4 && now >= hostGNextAt && now < hostGoAt - 0.3) {
            // Send the go signal a few times; a client only takes the first one.
            double leftMs = (hostGoAt - now) * 1000.0;
            if (leftMs < 100.0) leftMs = 100.0;
            string msg = LOBBY_MARK + "|G|" + hostNonce + "|" + int(leftMs);
            if (SendRaw(msg)) { hostGSends++; hostGNextAt = now + 0.14; }
            else hostGNextAt = now + 0.01;
        }
    }
    // Guests: if the go message was dropped, the host's lobby data fg_go still says to start.
    if (!Hosting() && pending && nonCasual && !syncArmed && !syncReqOk && !LocalElimSpectator()) {
        string go = Together::LobbyData("fg_go");
        if (go != "" && go == curNonce) {
            if (syncSawGoAt < 0) syncSawGoAt = now;
            else if (now - syncSawGoAt > READY_FALLBACK_DELAY) {
                syncHandledGo = go;
                ArmSyncStart(now + 1.2);
            }
        } else syncSawGoAt = -1;
    }
    // At the go time every racer starts the unranked race (Race::StartUnranked), within message latency of each other.
    if (syncArmed) {
        if (LocalElimSpectator() || !pending || !nonCasual) {
            syncArmed = false;
        } else if (now >= syncGoAt) {
            if (Race::OnTrack() && Race::StartUnranked()) {
                syncArmed = false;
                syncReqOk = true;
                Log::Info("BALLASTLIVE sync start fired (phase=" + Race::Phase() + ") at " + formatFloat(now - syncGoAt, "", 0, 3) + "s after go");
            } else if (now >= syncGiveUpAt) {
                syncArmed = false;
                holdReleasedForRound = true;
                if (holdStartActive) { Race::HoldStart(false); holdStartActive = false; }
                Notice("Could not start automatically - press Play in the game.");
            }
        }
    }
    // Keep the pre-race Play menu hidden while waiting / counting down, so nobody can start early.
    // Eliminated spectators keep it hidden for the whole round: they never get Play again this match.
    bool onStartScreen = localPhase == PHASE_PLAYING && Race::OnTrack() && Race::Phase() == 0;
    bool elimSpec = LocalElimSpectator();
    string msNow = MatchState();
    bool wantHold = onStartScreen && !holdReleasedForRound &&
        ((pending && nonCasual) || (elimSpec && msNow != "idle"));
    if (wantHold) {
        if (!holdStartActive && Race::HoldStart(true)) holdStartActive = true;
    } else if (holdStartActive) {
        Race::HoldStart(false);
        holdStartActive = false;
    }
}

void RefreshReadyUi(double now) {
    if (readyWindow is null) return;
    bool inLobby = InLobby();
    string mode = ActiveMode();
    string ms = MatchState();
    bool elimSpec = LocalElimSpectator();
    // OUT spectators get no Ready Up panel (the host keeps it to run the next round).
    bool show = inLobby && mode != MODE_CASUAL && ms == "pending" && localPhase == PHASE_PLAYING && Race::OnTrack() && Race::Phase() == 0 &&
                VoteNonce() == "" && (!elimSpec || Hosting());
    if (readyWindow.visible != show) readyWindow.visible = show;
    if (!show) return;
    string titleText = (mode == MODE_COMPETITIVE ? "Competitive" : ("Elimination   Round " + ActiveRound() + "/" + ActiveRounds())) + "   -   Ready Up";
    string status = "";
    bool counting = syncArmed || (Hosting() && hostSyncActive);
    if (counting && !elimSpec) {
        double at = syncArmed ? syncGoAt : hostGoAt;
        int secsLeft = int(Math::ceil(at - now));
        if (secsLeft < 0) secsLeft = 0;
        status = "Starting in " + secsLeft + "s - everyone's Play fires together.";
    } else if (elimSpec) {
        if (counting) {
            double at = syncArmed ? syncGoAt : hostGoAt;
            int secsLeft = int(Math::ceil(at - now));
            if (secsLeft < 0) secsLeft = 0;
            status = "You are OUT - spectating in free camera.\nStarting in " + secsLeft + "s - the racers' Play fires together.";
        } else {
            status = "You are OUT - spectating in free camera.\nReady " + ReadyCount() + "/" + ReadyTotal() + " racers ready.\nStart Now begins the round, or it starts automatically when all racers are ready.";
        }
    } else {
        status = "Ready " + ReadyCount() + "/" + ReadyTotal() + (LocalIsReady() ? "   (you are ready)" : "") + "\n";
        if (Hosting()) status += "Starts automatically when everyone is ready. Start Now begins with whoever is ready.";
        else status += "Click Ready when you are on the start screen. Everyone's Play fires together after the host's 3s countdown.";
    }
    if (readyTitleText.text != titleText) readyTitleText.text = titleText;
    if (readyStatusText.text != status) readyStatusText.text = status;
    bool showReady = !counting && !LocalIsReady() && !elimSpec;
    if (readyButton.visible != showReady) readyButton.visible = showReady;
    bool showForce = Hosting() && !hostSyncActive;
    if (forceStartButton.visible != showForce) forceStartButton.visible = showForce;
}

void ClearLobbyRuntime() {
    ResetSyncState();
    ClearGhosts();
    StopReplay();
    ResetBlobs();
    memberIds.resize(0);
    memberNames.resize(0);
    colorOrder.resize(0);
    lobbyMemberCount = 0;
    publishedBy = "";
    hostPhase = "lobby";
    hostNonce = "";
    selKind = "";
    selId = "";
    selName = "";
    localPhase = PHASE_LOBBY;
    expectedNonce = "";
    expectedKind = "";
    expectedId = "";
    followNonce = "";
    lastGuestPhase = "";
    lastGuestNonce = "";
    openingMapNumber = -1;
    loadingSince = -1;
    startedAt = -1;
    phaseSeenAt = -100;
    errorSent = false;
    rosterChanged = true;
    hostMode = MODE_CASUAL;
    hostLimit = 300;
    hostRounds = 5;
    hostMatch = "idle";
    hostRound = 0;
    hostElimRoundDone = false;
    hostVote = "";
    hostVoteEnd = -1;
    hostVoteIdx = -1;
    hostCandCount = 0;
    hostVoteVoterIds.resize(0);
    voteSeenNonce = "";
    voteBuiltNonce = "";
    voteStyledChoice = -2;
    matchRunning = false;
    lastMatchStateSeen = "";
    localBest = -1;
    localRoundStatus = 0;
    localElimOut = false;
    localFinishedCaptured = false;
    hadRaceActive = false;
    baselineFalls = 0;
    baselineRestarts = 0;
    baselineRespawns = 0;
    baselineRunId = -1;
    bestReplay = "";
    blobStartedThisMatch = false;
    resultsAt = -100;
    pendingVoteMsg = "";
    myVoteIndex = -1;
    compStartAt = -100;
    playlistKind.resize(0);
    playlistId.resize(0);
    playlistName.resize(0);
    usingSteamList = false;
    steamQuery = -1;
    fallbackIndex = 0;
    if (workshopDetailsQuery >= 0) { Workshop::Forget(workshopDetailsQuery); workshopDetailsQuery = -1; }
    if (randomQuery >= 0) { Workshop::Forget(randomQuery); randomQuery = -1; randomPoolState = 0; }
    CancelRandomNewSearch();
    randomNewPage = 1;
    pendingNewReply = "";
    lastNewMapReplyNonce = "";
    workshopPreviewKey = "";
    workshopPreviewPath = "";
    imageForKind = "";
    imageForId = "";
    imagePath = "";
}


void UpdateLobbyPresence(double now) {
    string state = Together::LobbyState();
    string lid = state == "in lobby" ? Together::LobbyId() : "";
    if (lid != trackedLobbyId) {
        ClearLobbyRuntime();
        trackedLobbyId = lid;
        lastMembersSync = -100;
        if (lid != "") {
            noticeUntil = 0;
            notice = "";
            Log::Info("BALLASTLIVE joined lobby " + lid);
            RefreshMyLook();
        } else Log::Info("BALLASTLIVE left lobby");
    }
    if (InLobby()) {
        EnsureHostData();
        SyncMembers(now);
    }
}


void HostStart() {
    if (!Hosting()) return;
    CancelRandomNewSearch();
    if (selKind == "" || selId == "") { Notice("Pick a track first."); return; }
    string mode = hostMode;
    if (mode == MODE_ELIMINATION) {
        if (hostRound <= 0) { hostRound = 1; hostElimRoundDone = false; }
        else if (hostElimRoundDone) {
            if (hostRound >= hostRounds) { Notice("All elimination rounds are complete."); return; }
            hostRound++;
            hostElimRoundDone = false;
        }
    } else {
        hostRound = 0;
        hostElimRoundDone = false;
    }
    double now = Host::Time();
    string nonce = Data::Digest(Together::OwnId() + "|" + formatFloat(now, "", 0, 3) + "|" + selId).substr(0, 10);
    expectedNonce = nonce;
    expectedKind = selKind;
    expectedId = selId;
    startedAt = now;
    loadingSince = now;
    errorSent = false;
    localPhase = PHASE_LOADING;
    hostMatch = (mode == MODE_CASUAL) ? "idle" : "pending";
    hostVote = "";
    hostCandCount = 0;
    hostVoteEnd = -1;
    hostVoteIdx = -1;
    hostVoteVoterIds.resize(0);
    bool keepElimOut = (mode == MODE_ELIMINATION && hostRound > 1);
    for (uint i = 0; i < ghosts.length(); i++) {
        ghosts[i].errNonce = "";
        ghosts[i].errText = "";
        if (!keepElimOut) ghosts[i].elimOut = false;
        ResetGhostVisual(ghosts[i]);
        ghosts[i].roundStatus = ghosts[i].elimOut ? 2 : 0;
    }
    ResetBlobs();
    StopReplay();
    localBest = -1;
    if (!keepElimOut) localElimOut = false;
    localRoundStatus = localElimOut ? 2 : 0;
    localFinishedCaptured = false;
    hadRaceActive = false;
    baselineFalls = 0;
    baselineRestarts = 0;
    baselineRespawns = 0;
    baselineRunId = -1;
    bestReplay = "";
    blobStartedThisMatch = false;
    matchRunning = false;
    lastMatchStateSeen = "";
    compStartAt = -100;
    ResetSyncState();
    PublishTrack();
    PublishRules();
    PublishMatch();
    PublishVote();
    Together::SetLobbyData("fg_nonce", nonce);
    PublishPhase("loading", nonce);
    Log::Info("BALLASTLIVE host start mode=" + mode + " " + selKind + ":" + selId + " round=" + hostRound + " nonce=" + nonce);
    if (!BeginOpenTrack(selKind, selId)) {
        localPhase = PHASE_LOBBY;
        hostMatch = "idle";
        PublishPhase("lobby", "");
        PublishMatch();
        Together::SetLobbyData("fg_nonce", "");
        hostNonce = "";
    }
}


void OnMatchRunning(double now) {
    matchRunning = true;
    string mode = ActiveMode();
    if (mode == MODE_ELIMINATION) {
        if (ActiveRound() <= 1) localElimOut = false;
    } else {
        localElimOut = false;
    }
    localBest = -1;
    localRoundStatus = (mode == MODE_ELIMINATION && localElimOut) ? 2 : 0;
    localFinishedCaptured = false;
    hadRaceActive = false;
    baselineFalls = 0;
    baselineRestarts = 0;
    baselineRespawns = 0;
    baselineRunId = -1;
    bestReplay = "";
    blobStartedThisMatch = false;
    resultsAt = -100;
    ResetBlobs();
    StopReplay();
    matchStartLocal = now;
    if (mode == MODE_COMPETITIVE) {
        // Synchronized start: the countdown already ran before Play, so the shared clock starts with the race.
        compStartAt = now;
        compDeadline = now + double(ActiveLimit());
    } else {
        compStartAt = -100;
        compDeadline = -100;
    }
    Log::Info("BALLASTLIVE match running mode=" + mode + " round=" + ActiveRound() + " elimOut=" + (localElimOut ? "1" : "0") + " phase=" + Race::Phase());
}

void SyncMatchState(double now) {
    string ms = MatchState();
    if (ms == lastMatchStateSeen) return;
    string prev = lastMatchStateSeen;
    lastMatchStateSeen = ms;
    Log::Info("BALLASTLIVE match state " + prev + " -> " + ms);
    if (ms == "running") {
        if (ActiveMode() != MODE_CASUAL) OnMatchRunning(now);
    } else {
        if (matchRunning) matchRunning = false;
        if (ms == "replay") {
            StartReplay(now);
        } else {
            StopReplay();
            if (ms == "results") {
                resultsAt = now;
                // Competitive is strict: once time is up, unfinished runs do not count.
                if (ActiveMode() == MODE_COMPETITIVE && !blobStartedThisMatch) StartSendingOwnBlob();
            }
        }
    }
}

bool CaptureCompFinish() {
    if (!Race::IsComplete()) {
        localFinishedCaptured = false;
        return false;
    }
    if (localFinishedCaptured) return false;
    double t = 0;
    if (Runs::Count() > 0 && Runs::IsFinished(0)) t = Runs::Time(0);
    if (t <= 0) return false;
    localFinishedCaptured = true;
    localRoundStatus = 1;
    if (localBest > 0 && t >= localBest) return false;
    localBest = t;
    bestReplay = Runs::Replay(0);
    Log::Info("BALLASTLIVE competitive finish " + formatFloat(t, "", 0, 3) + " best=" + formatFloat(localBest, "", 0, 3));
    return true;
}

void UpdateLocalMatch(double now) {
    string mode = ActiveMode();
    if (mode == MODE_COMPETITIVE) {
        if (MatchState() == "running") CaptureCompFinish();
        return;
    }
    if (!matchRunning || MatchState() != "running") return;
    if (mode == MODE_ELIMINATION) {
        if (localElimOut || localRoundStatus != 0) return;
        bool complete = Race::IsComplete();
        bool active = Race::IsActive();
        int rid = Race::RunId();
        if (complete) {
            double t = 0;
            if (Runs::Count() > 0 && Runs::IsFinished(0)) t = Runs::Time(0);
            if (t > 0) {
                localBest = t;
                localRoundStatus = 1;
                localFinishedCaptured = true;
                bestReplay = Runs::Replay(0);
                Log::Info("BALLASTLIVE elimination finish " + formatFloat(t, "", 0, 3));
                Notice("Finished in " + formatFloat(t, "", 0, 3) + " - watching the rest of the round.");
            }
            return;
        }
        if (!hadRaceActive) {
            if (active) {
                hadRaceActive = true;
                baselineFalls = Race::Falls();
                baselineRestarts = Race::Restarts();
                baselineRespawns = Race::Respawns();
                baselineRunId = rid;
                Log::Info("BALLASTLIVE elimination life started falls=" + baselineFalls + " restarts=" + baselineRestarts + " respawns=" + baselineRespawns + " run=" + rid);
            }
            return;
        }
        if (!active) return;
        bool eliminated = false;
        if (Race::Falls() > baselineFalls) eliminated = true;
        else if (Race::Restarts() > baselineRestarts) eliminated = true;
        else if (Race::Respawns() > baselineRespawns) eliminated = true;
        else if (rid >= 0 && baselineRunId >= 0 && rid != baselineRunId) eliminated = true;
        if (eliminated) {
            localRoundStatus = 2;
            localElimOut = true;
            localBest = 0;
            // Tell the others right away, before the ball is hidden and the free camera takes over (no ball to read then).
            lastTelemetryAt = -100.0;
            SendTelemetry(now);
            Notice("Out! You are eliminated - spectating in free camera for the rest of the match.");
            Log::Info("BALLASTLIVE elimination OUT round=" + ActiveRound());
        }
    }
}

int ElimStatusForHost(const string &in id, double now) {
    if (id == Together::OwnId()) return localRoundStatus;
    FriendGhost@ g = FindGhost(id);
    if (g is null) return 2;
    if (g.elimOut) return 2;
    if (g.roundStatus == 1 || g.roundStatus == 2) return g.roundStatus;
    if (now - g.lastRecv > 5.0) return 2;
    return 0;
}

void HostEndElimRound() {
    if (!Hosting() || hostMode != MODE_ELIMINATION || hostMatch != "running") return;
    double now = Host::Time();
    for (uint i = 0; i < ghosts.length(); i++) {
        if (ElimStatusForHost(ghosts[i].id, now) == 2) ghosts[i].elimOut = true;
    }
    if (localRoundStatus == 2) localElimOut = true;
    hostElimRoundDone = true;
    SetHostMatch("results");
    Log::Info("BALLASTLIVE elimination round ended round=" + hostRound);
}

void UpdateHostMatch(double now) {
    if (!Hosting()) return;
    if (hostMatch == "pending" && hostMode != MODE_CASUAL) {
        bool raceOn = localPhase == PHASE_PLAYING && Race::OnTrack() && (Race::IsActive() || Race::IsComplete());
        // An eliminated host never presses Play: the game countdown after the racers' Play (go + 1.25s) starts the round.
        bool hostOutStart = hostMode == MODE_ELIMINATION && localElimOut && hostSyncActive && hostGoAt > 0 && now >= hostGoAt + ELIM_START_DELAY;
        if (raceOn || hostOutStart) {
            SetHostMatch("running");
            Notice(hostMode == MODE_COMPETITIVE ? "Timer started!" : "Round started!");
        }
        return;
    }
    if (hostMatch == "running" && hostMode == MODE_COMPETITIVE) {
        if (now >= compDeadline) {
            SetHostMatch("results");
            Notice("Time is up!");
        }
    } else if (hostMatch == "running" && hostMode == MODE_ELIMINATION) {
        bool allDone = true;
        for (uint i = 0; i < memberIds.length(); i++) {
            if (memberIds[i] == Together::OwnId()) continue;
            if (ElimStatusForHost(memberIds[i], now) == 0) { allDone = false; break; }
        }
        if (localRoundStatus == 0) allDone = false;
        if (allDone) HostEndElimRound();
    } else if (hostMatch == "replay") {
        if (!replayActive || now - replayStartedAt > replayMaxDur + 1.5) SetHostMatch("results");
    }
}

void HandleTelemetry(FriendGhost@ g, array<string>@ p, double now) {
    if (p.length() != 16) return;
    if (p[3] == "" || p[3].length() > 64) return;
    double x = parseFloat(p[6]), y = parseFloat(p[7]), z = parseFloat(p[8]);
    double vx = parseFloat(p[9]), vy = parseFloat(p[10]), vz = parseFloat(p[11]);
    if (!Finite(x) || !Finite(y) || !Finite(z) || !Finite(vx) || !Finite(vy) || !Finite(vz)) return;
    double el = parseFloat(p[5]);
    g.elapsed = Finite(el) && el > 0 ? el : 0;
    bool sameTrack = g.hasPos && g.trackHash == p[3] && g.lastRecv > 0 && (now - g.lastRecv) < 0.6;
    if (sameTrack) {
        double curX, curY, curZ;
        GhostPos(g, now, curX, curY, curZ);
        g.prevX = curX; g.prevY = curY; g.prevZ = curZ;
        g.segStart = now;
        g.segDur = 0.16;
    } else {
        g.prevX = x; g.prevY = y; g.prevZ = z;
        g.segStart = now;
        g.segDur = 0.05;
    }
    if (g.trackHash != p[3]) {
        if (g.trailId != 0) { Draw::Remove(g.trailId); g.trailId = 0; }
        g.trail.resize(0);
    }
    g.targetX = x; g.targetY = y; g.targetZ = z;
    g.velX = vx; g.velY = vy; g.velZ = vz;
    g.trackHash = p[3];
    g.lastRecv = now;
    g.lastSeen = now;
    g.seq = int(parseInt(p[2]));
    g.state = int(parseInt(p[4]));
    g.cp = int(parseInt(p[12]));
    g.cpTotal = int(parseInt(p[13]));
    double bt = parseFloat(p[14]);
    g.bestTime = Finite(bt) && bt > 0 ? bt : 0;
    g.roundStatus = int(parseInt(p[15]));
    if (ActiveMode() == MODE_ELIMINATION && g.elimOut) g.roundStatus = 2;
    g.hasPos = true;
    g.errNonce = "";
    g.errText = "";
    if (!showTrails) return;
    g.trail.insertLast(x);
    g.trail.insertLast(y);
    g.trail.insertLast(z);
    while (g.trail.length() > 24 * 3) {
        g.trail.removeAt(0);
        g.trail.removeAt(0);
        g.trail.removeAt(0);
    }
    if (g.trail.length() >= 6 && now - g.lastTrail > 0.08) {
        g.lastTrail = now;
        double r, gg, b;
        Palette(g.color, r, gg, b);
        if (g.trailId == 0) g.trailId = Draw::Tube(g.trail, 3.0, float(r), float(gg), float(b), false, 0.55f);
        else Draw::Retube(g.trailId, g.trail, 3.0);
    }
}

void HostRecordVote(const string &in voter, int idx) {
    if (!Hosting() || hostVote == "" || idx < 0 || idx >= hostCandCount) return;
    for (uint i = 0; i < hostVoteVoterIds.length(); i++) {
        if (hostVoteVoterIds[i] == voter) return;
    }
    hostVoteVoterIds.insertLast(voter);
    if (uint(idx) < hostVoteCounts.length()) hostVoteCounts[idx]++;
    PublishVote();
}

void OpenVote() {
    if (!Hosting()) return;
    if (playlistId.length() < 2) { Notice("Add at least 2 maps to the playlist first."); return; }
    if (hostPhase == "loading") { Notice("Wait for the map to finish loading."); return; }
    double now = Host::Time();
    hostVote = Data::Digest(Together::OwnId() + "|" + formatFloat(now, "", 0, 3) + "|vote").substr(0, 10);
    hostCandKind.resize(0);
    hostCandId.resize(0);
    hostCandName.resize(0);
    hostCandCount = int(playlistId.length());
    if (hostCandCount > 3) hostCandCount = 3;
    for (int i = 0; i < hostCandCount; i++) {
        hostCandKind.insertLast(playlistKind[i]);
        hostCandId.insertLast(playlistId[i]);
        hostCandName.insertLast(playlistName[i]);
    }
    hostVoteCounts.resize(3);
    for (uint i = 0; i < 3; i++) hostVoteCounts[i] = 0;
    hostVoteVoterIds.resize(0);
    hostVoteIdx = -1;
    hostVoteEnd = now + 15.0;
    PublishVote();
    voteBuiltNonce = "";
    voteStyledChoice = -2;
    Log::Info("BALLASTLIVE vote opened candidates=" + hostCandCount);
}

void FinishVote() {
    if (!Hosting() || hostVote == "") return;
    int bestIdx = 0;
    int bestCount = -1;
    for (int i = 0; i < hostCandCount; i++) {
        int c = i < int(hostVoteCounts.length()) ? hostVoteCounts[i] : 0;
        if (c > bestCount) { bestCount = c; bestIdx = i; }
    }
    if (hostVoteIdx >= 0 && hostVoteIdx < hostCandCount) {
        int hc = hostVoteIdx < int(hostVoteCounts.length()) ? hostVoteCounts[hostVoteIdx] : 0;
        if (hc == bestCount) bestIdx = hostVoteIdx;
    }
    string kind = hostCandKind[bestIdx];
    string id = hostCandId[bestIdx];
    string name = hostCandName[bestIdx];
    for (int i = int(playlistId.length()) - 1; i >= 0; i--) {
        if (i < int(playlistKind.length()) && playlistKind[i] == kind && playlistId[i] == id) {
            playlistKind.removeAt(i);
            playlistId.removeAt(i);
            playlistName.removeAt(i);
            break;
        }
    }
    hostVote = "";
    hostCandCount = 0;
    hostVoteIdx = -1;
    hostVoteEnd = -1;
    hostVoteVoterIds.resize(0);
    PublishVote();
    selKind = kind;
    selId = id;
    selName = name;
    PublishTrack();
    Notice("Vote winner: " + selName);
    Log::Info("BALLASTLIVE vote winner " + selName + " (" + kind + ":" + id + ")");
    HostStart();
}

void UpdateVote(double now) {
    if (Hosting() && hostVote != "") {
        bool allVoted = memberIds.length() > 0 && hostVoteVoterIds.length() >= memberIds.length();
        if (allVoted || now >= hostVoteEnd) FinishVote();
    }
    string nonce = VoteNonce();
    if (nonce != voteSeenNonce) {
        voteSeenNonce = nonce;
        voteBuiltNonce = "";
        voteStyledChoice = -2;
        myVoteIndex = -1;
        pendingVoteMsg = "";
        if (nonce != "") lastVoteImagePoll = -100;
    }
    if (!Hosting() && pendingVoteMsg != "") {
        if (nonce == "" || !InLobby()) pendingVoteMsg = "";
        else if (SendRaw(pendingVoteMsg)) pendingVoteMsg = "";
    }
}

void HandleBlobMessage(const string &in from, array<string>@ p, double now) {
    if (p[1] == "B" && p.length() >= 4) {
        int total = int(parseInt(p[2]));
        string dig = p[3];
        if (total <= 0 || total > MAX_BLOB || dig.length() != 64) return;
        ReplayBlob@ b = EnsureBlob(from);
        b.total = total;
        b.digest = dig;
        b.data = "";
        b.json = "";
        b.done = false;
        b.lastAt = now;
    } else if (p[1] == "C" && p.length() >= 4) {
        ReplayBlob@ b = FindBlob(from);
        if (b is null || b.done || b.total <= 0) return;
        int off = int(parseInt(p[2]));
        string chunk = p[3];
        if (off == int(b.data.length()) && b.data.length() + chunk.length() <= uint(b.total)) {
            b.data += chunk;
            b.lastAt = now;
        }
    } else if (p[1] == "Z" && p.length() >= 3) {
        ReplayBlob@ b = FindBlob(from);
        if (b is null || b.done) return;
        if (b.data.length() != uint(b.total) || p[2] != b.digest) return;
        string raw = Data::Unpack(b.data);
        if (raw != "" && Data::Digest(raw) == b.digest) {
            b.json = raw;
            b.done = true;
        }
        b.lastAt = now;
    }
}

void ReceiveMessages(double now) {
    string from, message;
    while (Together::NextPluginMessage(from, message)) {
        if (from == Together::OwnId()) continue;
        array<string>@ p = message.split("|");
        if (p.length() < 2 || p[0] != LOBBY_MARK) continue;
        FriendGhost@ g = EnsureGhost(from);
        g.lastSeen = now;
        if (p[1] == "T" && p.length() == 16) {
            HandleTelemetry(g, p, now);
        } else if (p[1] == "E" && p.length() >= 4) {
            g.errNonce = p[2];
            g.errText = p[3];
        } else if (p[1] == "V" && p.length() >= 4) {
            if (Hosting() && p[2] == hostVote) HostRecordVote(from, int(parseInt(p[3])));
        } else if (p[1] == "L" && p.length() >= 3) {
            string raw = Data::Unpack(p[2]);
            if (raw != "" && raw != g.look) g.look = raw;
        } else if (p[1] == "R" && p.length() >= 3) {
            if (Hosting() && hostMatch == "pending" && p[2] == hostNonce) HostMarkReady(from);
        } else if (p[1] == "G" && p.length() >= 4) {
            if (!Hosting() && p[2] != "" && p[2] == Together::LobbyData("fg_nonce") && !syncArmed && !syncReqOk &&
                MatchState() == "pending" && ActiveMode() != MODE_CASUAL) {
                double lead = parseFloat(p[3]) / 1000.0;
                if (!Finite(lead) || lead < 0.0) lead = 0.0;
                if (lead > SYNC_LEAD + 2.0) lead = SYNC_LEAD;
                syncHandledGo = p[2];
                ArmSyncStart(now + lead);
            }
        } else if (p[1] == "NQ" && p.length() >= 4) {
            if (!Hosting()) HandleNewMapQuery(p, now);
        } else if (p[1] == "NR" && p.length() >= 4) {
            if (Hosting()) HandleNewMapReply(from, p);
        } else if (p[1] == "B" || p[1] == "C" || p[1] == "Z") {
            HandleBlobMessage(from, p, now);
        }
    }
}

void UpdateFollow() {
    if (Hosting() || !InLobby()) return;
    string phase = Together::LobbyData("fg_phase");
    string nonce = Together::LobbyData("fg_nonce");
    string kind = Together::LobbyData("fg_kind");
    string id = Together::LobbyData("fg_id");
    if (phase != lastGuestPhase || nonce != lastGuestNonce) {
        lastGuestPhase = phase;
        lastGuestNonce = nonce;
        phaseSeenAt = Host::Time();
    }
    if (phase == "loading" || phase == "playing") {
        if (nonce == "" || kind == "" || id == "") return;
        if (nonce == followNonce) return;
        followNonce = nonce;
        expectedNonce = nonce;
        expectedKind = kind;
        expectedId = id;
        errorSent = false;
        Log::Info("BALLASTLIVE following host to " + kind + ":" + id + " nonce=" + nonce);
        if (BeginOpenTrack(kind, id)) {
            localPhase = PHASE_LOADING;
            loadingSince = Host::Time();
        } else {
            localPhase = PHASE_LOBBY;
            if (!errorSent) { errorSent = true; SendErr(nonce, "could not open map"); }
        }
    } else if (phase == "lobby") {
        followNonce = "";
        localPhase = PHASE_LOBBY;
    }
}

void UpdateLoading(double now) {
    if (localPhase != PHASE_LOADING) return;
    if (expectedKind == "workshop") {
        string st = Tracks::OpenState();
        if (st.findFirst("error") == 0) {
            Notice("Workshop map failed: " + st);
            if (!errorSent && expectedNonce != "") {
                errorSent = true;
                SendErr(expectedNonce, st);
            }
            localPhase = PHASE_LOBBY;
            if (Hosting()) {
                hostMatch = "idle";
                PublishPhase("lobby", "");
                PublishMatch();
                Together::SetLobbyData("fg_nonce", "");
                hostNonce = "";
            }
            return;
        }
    }
    if (Host::MapNumber() != openingMapNumber && Race::OnTrack() && Race::TrackKey() != "") {
        localPhase = PHASE_PLAYING;
        myTrackKey = Race::TrackKey();
        myTrackHash = TrackHash(myTrackKey);
        lastTelemetryAt = -100;
        Log::Info("BALLASTLIVE map loaded: " + myTrackKey + " hash=" + myTrackHash);
        if (window.visible) window.visible = false;
        return;
    }
    if (now - loadingSince > 300) {
        string st = Tracks::OpenState();
        Notice("Still loading" + (st != "" ? " (" + st + ")" : "") + "...");
        loadingSince = now;
    }
}

void StartHostMatchIfNeeded() {
    if (!Hosting()) return;
    // Non-casual matches leave "pending" only when the host's own race becomes active
    // (the host presses Play and the game's countdown ends), so the timer and round start together.
    if (hostMode == MODE_CASUAL && hostMatch == "pending") SetHostMatch("idle");
}

void CheckHostReady(double now) {
    if (!Hosting() || hostPhase != "loading" || localPhase != PHASE_PLAYING || myTrackHash == "") return;
    int need = 0;
    int ready = 0;
    array<string>@ ids = Together::LobbyMemberIds();
    if (ids is null) return;
    for (uint i = 0; i < ids.length(); i++) {
        if (ids[i] == Together::OwnId()) continue;
        need++;
        FriendGhost@ g = FindGhost(ids[i]);
        if (g !is null && g.hasPos && g.trackHash == myTrackHash && g.lastRecv >= startedAt - 0.01) ready++;
    }
    if (ready >= need) {
        PublishPhase("playing", hostNonce);
        StartHostMatchIfNeeded();
        Log::Info("BALLASTLIVE all players on the map; playing");
    } else if (now - startedAt > 90) {
        PublishPhase("playing", hostNonce);
        StartHostMatchIfNeeded();
        Notice("Some friends are still loading; continuing anyway.");
    }
}

void UpdateTrackCache() {
    string key = "";
    if (Race::OnTrack()) key = Race::TrackKey();
    if (key != myTrackKey) {
        myTrackKey = key;
        myTrackHash = TrackHash(key);
        Log::Info("BALLASTLIVE track now '" + myTrackKey + "' hash=" + myTrackHash);
        for (uint i = 0; i < ghosts.length(); i++) ResetGhostVisual(ghosts[i]);
    }
}

bool TelemetryAllowed() {
    if (!InLobby()) return false;
    if (Voting()) return false;
    string ms = MatchState();
    if (ms == "results" || ms == "replay") return false;
    return true;
}

void SendTelemetry(double now) {
    if (!TelemetryAllowed()) return;
    if (!Race::OnTrack() || myTrackHash == "") return;
    if (now - lastTelemetryAt < TELEMETRY_INTERVAL) return;
    double x = 0, y = 0, z = 0;
    if (!Race::BallPosition(x, y, z)) return;
    double vx = 0, vy = 0, vz = 0;
    if (!Race::BallVelocity(vx, vy, vz)) { vx = 0; vy = 0; vz = 0; }
    if (!Finite(x) || !Finite(y) || !Finite(z) || !Finite(vx) || !Finite(vy) || !Finite(vz)) return;
    int state = 0;
    if (Race::IsComplete()) state = 3;
    else if (Race::IsPractice()) state = 2;
    else if (Race::IsActive()) state = 1;
    double elapsed = Runs::Elapsed();
    if (elapsed < 0 || !Finite(elapsed)) elapsed = 0;
    int cp = Race::CurrentCheckpoint();
    int total = Race::CheckpointCount();
    string bestText = localBest > 0 ? formatFloat(localBest, "", 0, 3) : "0";
    string msg = LOBBY_MARK + "|T|" + telemetrySeq + "|" + myTrackHash + "|" + state + "|" +
        formatFloat(elapsed, "", 0, 2) + "|" +
        formatFloat(x, "", 0, 1) + "|" + formatFloat(y, "", 0, 1) + "|" + formatFloat(z, "", 0, 1) + "|" +
        formatFloat(vx, "", 0, 1) + "|" + formatFloat(vy, "", 0, 1) + "|" + formatFloat(vz, "", 0, 1) + "|" +
        cp + "|" + total + "|" + bestText + "|" + localRoundStatus;
    if (SendRaw(msg)) {
        telemetrySeq++;
        lastTelemetryAt = now;
    }
}

// Approximate glyph width in units of the font size for the game's CocogoosePro font.
double GlyphUnits(const string &in ch) {
    if (ch == " ") return 0.70;
    if ("ilIjtf.,:;'!|".findFirst(ch) >= 0) return 0.50;
    if ("()[]".findFirst(ch) >= 0) return 0.65;
    if (ch == "-") return 0.75;
    if ("mwMW".findFirst(ch) >= 0) return 1.45;
    if (ch == "r") return 0.78;
    if (ch == "s") return 0.92;
    if ("abcdefghijklmnopqrstuvwxyz".findFirst(ch) >= 0) return 1.02;
    return 1.15;                                    // uppercase, digits and other ASCII
}

// Pixel width of a player name drawn at the label font size (13). UTF-8 multibyte characters count once.
double MeasureName(const string &in name) {
    double units = 0;
    uint i = 0;
    uint n = name.length();
    while (i < n) {
        uint c = name[i];
        if (c >= 0xF0) { units += 2.6; i += 4; }        // 4-byte (emoji etc.)
        else if (c >= 0xE0) { units += 2.1; i += 3; }   // 3-byte (CJK etc.)
        else if (c >= 0xC0) { units += 1.25; i += 2; }  // 2-byte (accented)
        else if (c >= 0x80) { i += 1; }                 // stray continuation byte
        else { units += GlyphUnits(name.substr(i, 1)); i += 1; }
    }
    // Label font is 13; window units are 1920x1080 viewport units (0.75 of a 2560x1440 pixel).
    return units * 13.0 * 0.75;
}

void UpdateGhostVisuals(double now) {
    string ms = MatchState();
    bool liveAllowed = InLobby() && !Voting() && ms != "results" && ms != "replay";
    if (!liveAllowed) {
        for (uint i = 0; i < ghosts.length(); i++) HideGhostShapes(ghosts[i]);
        for (uint k = 0; k < labelWindows.length(); k++) {
            if (labelWindows[k] !is null && labelWindows[k].visible) labelWindows[k].visible = false;
        }
        return;
    }
    bool elim = ActiveMode() == MODE_ELIMINATION && (ms == "running" || ms == "pending");
    int slot = 0;
    for (uint i = 0; i < ghosts.length(); i++) {
        FriendGhost@ g = ghosts[i];
        bool hiddenRound = elim && g.roundStatus != 0;
        bool live = myTrackHash != "" && g.hasPos && g.trackHash == myTrackHash && (now - g.lastRecv) <= STALE_SECONDS && !hiddenRound;
        if (!live) {
            HideGhostShapes(g);
            continue;
        }
        double x, y, z;
        GhostPos(g, now, x, y, z);
        double r, gg, b;
        Palette(g.color, r, gg, b);
        // Ball: the game's real player ball in the friend's own look once their look token has arrived,
        // with a plain coloured sphere (same radius) as the fallback.
        if (g.ballId != 0 && g.ballLook != g.look) {
            Draw::Remove(g.ballId);
            g.ballId = 0;
            g.ballLook = "";
            g.ballIsLive = false;
            g.labelHidden = false;
            g.showing = false;
        }
        if (g.ballId == 0) {
            g.ballLook = g.look;
            g.ballIsLive = false;
            g.labelHidden = false;
            if (g.look != "") {
                int lb = Ghosts::LiveBall(g.look, g.name, true, false);
                if (lb != 0) {
                    g.ballId = lb;
                    g.ballIsLive = true;
                }
            }
            // Same radius as the game's player ball (its Sphere: 50 x 0.95 = 47.5).
            if (g.ballId == 0) g.ballId = Draw::Ball(47.5, float(r), float(gg), float(b), true);
            g.showing = false;
        }
        if (g.ballId != 0) {
            if (!g.showing) Draw::Show(g.ballId, true);
            if (g.ballIsLive) {
                // We draw our own coloured, dynamic-width name tag, so hide the ball's own tag.
                if (!g.labelHidden && Ghosts::ShowBallName(g.ballId, false)) g.labelHidden = true;
                Ghosts::MoveLiveBall(g.ballId, x, y, z, g.velX, g.velY, g.velZ);
            } else {
                Draw::Move(g.ballId, x, y, z);
            }
            if (g.trailId != 0 && !g.showing) Draw::Show(g.trailId, true);
            g.showing = true;
        }
        float sx = 0, sy = 0;
        if (Camera::Project(x, y, z + 70.0, sx, sy) && slot < int(labelWindows.length())) {
            UI::Window@ lw = labelWindows[slot];
            UI::Text@ lt = labelTexts[slot];
            if (lt.text != g.name) lt.text = g.name;
            if (g.nameWidth < 0) g.nameWidth = MeasureName(g.name);
            float boxW = float(g.nameWidth + 14.0);
            if (!lw.visible) lw.visible = true;
            lw.SetRect(float(sx) - boxW * 0.5, float(sy - 30.0), boxW, 24.0f);
            if (labelColors[slot] != g.color) {
                lt.SetColor(float(r), float(gg), float(b), 1.0f);
                labelColors[slot] = g.color;
            }
            slot++;
        }
    }
    for (uint k = uint(slot); k < labelWindows.length(); k++) {
        if (labelWindows[k].visible) labelWindows[k].visible = false;
    }
}

// --- Spectator follow-cam: in Elimination, finished or OUT players watch the leading racer. ---
void ReleaseSpectatorCamera() {
    if (camManual && Camera::IsTaken()) Camera::Release();
    camManual = false;
    camTargetId = "";
    camTargetName = "";
    camHasPos = false;
}

void UpdateSpectatorCamera(double now, double dt) {
    // Finished racers watch the leader through the plugin camera; OUT players are in the game's own free camera.
    bool spectating = InLobby() && ActiveMode() == MODE_ELIMINATION && MatchState() == "running" && localRoundStatus == 1 && !Voting() && Race::OnTrack();
    if (!spectating) { ReleaseSpectatorCamera(); return; }
    // Pick the racer furthest along: highest checkpoint, then longest uninterrupted run.
    int best = -1;
    double bestCp = -1e9, bestElapsed = -1e9;
    for (uint i = 0; i < ghosts.length(); i++) {
        FriendGhost@ g = ghosts[i];
        if (g.roundStatus != 0 || g.state != 1) continue;           // only racers still going this round
        if (!g.hasPos || myTrackHash == "" || g.trackHash != myTrackHash) continue;
        if (now - g.lastRecv > STALE_SECONDS) continue;
        double cpv = double(g.cp);
        double elv = g.elapsed;
        if (best < 0 || cpv > bestCp || (cpv == bestCp && elv > bestElapsed)) {
            best = int(i);
            bestCp = cpv;
            bestElapsed = elv;
        }
    }
    if (best < 0) { ReleaseSpectatorCamera(); return; }
    FriendGhost@ t = ghosts[best];
    if (!camManual) {
        if (!Camera::Take()) return;                                // another plugin has the camera
        camManual = true;
        camHasPos = false;
    }
    if (camTargetId != t.id) {
        camTargetId = t.id;
        camHasPos = false;
    }
    camTargetName = t.name;
    double px, py, pz;
    GhostPos(t, now, px, py, pz);
    double vx = t.velX, vy = t.velY;
    double sp = Math::sqrt(vx * vx + vy * vy);
    if (sp > 60.0) camYaw = Math::atan2(vy, vx) * 180.0 / 3.14159265;
    double yr = camYaw * 3.14159265 / 180.0;
    double fx = Math::cos(yr), fy = Math::sin(yr);
    double lx = px + fx * 60.0, ly = py + fy * 60.0, lz = pz + 30.0;
    double dx = px - fx * 440.0, dy = py - fy * 440.0, dz = pz + 240.0;
    double clear = 1.0;
    if (Camera::Sweep(lx, ly, lz, dx, dy, dz, 24.0, clear) && clear < 1.0) {
        double f = clear * 0.92;
        if (f < 0.18) f = 0.18;
        dx = lx + (dx - lx) * f;
        dy = ly + (dy - ly) * f;
        dz = lz + (dz - lz) * f;
    }
    double a = dt;
    if (a < 0.0) a = 0.0;
    if (a > 0.1) a = 0.1;
    if (!camHasPos) {
        camX = dx; camY = dy; camZ = dz;
        camLookX = lx; camLookY = ly; camLookZ = lz;
        camHasPos = true;
    } else {
        double k = 1.0 - Math::pow(0.36787944, a / 0.11);
        double kl = 1.0 - Math::pow(0.36787944, a / 0.05);
        camX += (dx - camX) * k;
        camY += (dy - camY) * k;
        camZ += (dz - camZ) * k;
        camLookX += (lx - camLookX) * kl;
        camLookY += (ly - camLookY) * kl;
        camLookZ += (lz - camLookZ) * kl;
    }
    double ldx = camLookX - camX, ldy = camLookY - camY, ldz = camLookZ - camZ;
    double horiz = Math::sqrt(ldx * ldx + ldy * ldy);
    double yaw = Math::atan2(ldy, ldx) * 180.0 / 3.14159265;
    double pitch = Math::atan2(ldz, horiz) * 180.0 / 3.14159265;
    Camera::Set(camX, camY, camZ, pitch, yaw, 88.0);
}

void HandleUiInput(double now) {
    if (menuButton.Clicked() || footerButton.Clicked() || Input::Pressed(Input::F7)) {
        window.visible = !window.visible;
        rosterChanged = true;
    }
    if (closeButton.Clicked() && window.visible) {
        window.visible = false;
        rosterChanged = true;
    }
    if (trailToggleButton.Clicked()) SetShowTrails(!showTrails);
    string state = Together::LobbyState();
    bool trying = state == "creating" || state == "joining";
    if (createButton.Clicked() && !InLobby() && !trying) {
        Together::CreateLobby(Together::Code, 16);
        Notice("Creating Steam lobby...");
    }
    if (inviteButton.Clicked() && Hosting()) {
        bool opened = Together::InviteDialog();
        string code = CODE_PREFIX + Together::LobbyId();
        bool copied = Host::SetClipboard(code);
        Log::Info("BALLASTLIVE Invite Friend clicked, InviteDialog=" + (opened ? "true" : "false") + " codeCopied=" + (copied ? "true" : "false"));
        if (opened) {
            if (copied) Notice("Steam invite dialog requested. If the Steam overlay doesn't open, the invite code was copied: " + code);
            else Notice("Steam invite dialog requested. Invite code: " + code);
        } else {
            if (copied) Notice("Steam invite dialog unavailable. Invite code copied: " + code);
            else Notice("Steam invite dialog unavailable. Invite code: " + code);
        }
    }
    if (copyButton.Clicked() && InLobby()) {
        string code = CODE_PREFIX + Together::LobbyId();
        if (Host::SetClipboard(code)) Notice("Copied invite code: " + code);
        else Notice("Lobby code: " + code);
    }
    if (leaveButton.Clicked() && InLobby()) {
        Together::LeaveLobby();
        Notice("Left lobby.");
    }
    if ((joinButton.Clicked() || codeInput.Submitted()) && !InLobby()) {
        string id = ParseLobbyCode(codeInput.typed);
        if (id == "") Notice("Enter a FGL1: invite code or numeric lobby id.");
        else { Together::JoinLobby(id); Notice("Joining lobby..."); }
    }
    if (findButton.Clicked() && !InLobby() && !trying) {
        foundIds.resize(0);
        foundLabels.resize(0);
        Together::FindLobbies();
        foundStartedAt = now;
        Notice("Searching for friend lobbies...");
    }
    for (uint i = 0; i < foundButtons.length(); i++) {
        if (foundButtons[i].Clicked() && i < foundIds.length()) {
            string id = foundIds[i];
            foundIds.resize(0);
            foundLabels.resize(0);
            Together::JoinLobby(id);
            Notice("Joining lobby...");
        }
    }

    if (Hosting() && InLobby()) {
        bool idleOk = hostMatch == "idle" || hostMatch == "results";
        if (modeCasualButton.Clicked() && idleOk && hostMode != MODE_CASUAL) {
            hostMode = MODE_CASUAL;
            hostRound = 0;
            hostElimRoundDone = false;
            hostMatch = "idle";
            ResetSyncState();
            PublishRules();
            PublishMatch();
            Notice("Mode: Casual");
        }
        if (modeCompButton.Clicked() && idleOk && hostMode != MODE_COMPETITIVE) {
            hostMode = MODE_COMPETITIVE;
            hostRound = 0;
            hostElimRoundDone = false;
            hostMatch = "idle";
            ResetSyncState();
            PublishRules();
            PublishMatch();
            Notice("Mode: Competitive");
        }
        if (modeElimButton.Clicked() && idleOk && hostMode != MODE_ELIMINATION) {
            hostMode = MODE_ELIMINATION;
            hostRound = 0;
            hostElimRoundDone = false;
            hostMatch = "idle";
            ResetSyncState();
            PublishRules();
            PublishMatch();
            Notice("Mode: Elimination");
        }
        if (hostMode == MODE_COMPETITIVE && idleOk) {
            for (uint i = 0; i < limitPresets.length(); i++) {
                if (limitPresets[i].Clicked()) {
                    hostLimit = LimitPresetValue(i);
                    PublishRules();
                    Notice("Time limit: " + (hostLimit / 60) + " min");
                }
            }
            if (limitApply.Clicked() || limitInput.Submitted()) {
                string txt = Trim(limitInput.typed);
                if (txt == "" || txt.findFirstNotOf("0123456789") >= 0) Notice("Enter minutes (1-60).");
                else {
                    int mins = int(parseInt(txt));
                    if (mins < 1 || mins > 60) Notice("Enter minutes (1-60).");
                    else {
                        hostLimit = mins * 60;
                        PublishRules();
                        Notice("Time limit: " + mins + " min");
                    }
                }
            }
        }
        if (hostMode == MODE_ELIMINATION && idleOk) {
            for (uint i = 0; i < roundsPresets.length(); i++) {
                if (roundsPresets[i].Clicked()) {
                    hostRounds = RoundsPresetValue(i);
                    PublishRules();
                    Notice("Elimination rounds: " + hostRounds);
                }
            }
        }
        if (addPlaylistButton.Clicked()) PlaylistAddSelected();
        if (clearPlaylistButton.Clicked()) PlaylistClear();
        if (voteButton.Clicked()) OpenVote();
        if (endRoundButton.Clicked() && hostMatch == "running") {
            if (hostMode == MODE_ELIMINATION) HostEndElimRound();
            else if (hostMode == MODE_COMPETITIVE) {
                SetHostMatch("results");
                Notice("Match ended.");
            }
        }
        if (nextOfficialButton.Clicked()) SelectOfficialNext();
        if (randomTrackButton.Clicked()) RequestRandomTrack();
        if (randomNewButton.Clicked()) RequestRandomNewTrack();
        if ((workshopSelectButton.Clicked() || workshopInput.Submitted())) SelectWorkshop();
        if (workshopListButton.Clicked()) OpenWorkshopPicker();
        if (startButton.Clicked() && hostPhase != "loading" && !Voting() && hostMatch == "idle") HostStart();
        if (continueButton.Clicked() && hostPhase == "loading") {
            PublishPhase("playing", hostNonce);
            StartHostMatchIfNeeded();
            Notice("Continuing; friends still loading can still join.");
        }
        if (backButton.Clicked() && hostPhase != "lobby") {
            localPhase = PHASE_LOBBY;
            hostMatch = "idle";
            hostRound = 0;
            hostElimRoundDone = false;
            localRoundStatus = 0;
            localElimOut = false;
            localBest = -1;
            matchRunning = false;
            ResetSyncState();
            hostVote = "";
            hostCandCount = 0;
            PublishPhase("lobby", "");
            PublishMatch();
            PublishVote();
            Together::SetLobbyData("fg_nonce", "");
            hostNonce = "";
            Notice("Back in lobby. Pick a track and press Start when ready.");
        }
    }

    if (workshopWindow.visible) {
        if (workshopCloseButton.Clicked()) { workshopWindow.visible = false; window.visible = true; }
        if (workshopRefreshButton.Clicked()) {
            LoadInstalledList();
            workshopPage = 0;
            usingSteamList = false;
            fallbackIndex = 0;
            steamQuery = -1;
            if (installedIds.length() == 0) StartSteamFallback();
            else Notice("Reloaded installed workshop list (" + int(installedIds.length()) + " maps).");
            BuildWorkshopList();
        }
        if (!usingSteamList) {
            string q = workshopSearchInput.typed;
            if (q != lastWorkshopSearch) {
                lastWorkshopSearch = q;
                workshopPage = 0;
                BuildWorkshopList();
            }
        }
        if (workshopPrevButton.Clicked()) {
            if (usingSteamList) {
                if (steamPage > 1) { StartSteamQuery(steamListName, steamPage - 1); BuildWorkshopList(); }
            } else if (workshopPage > 0) {
                workshopPage--;
                BuildWorkshopList();
            }
        }
        if (workshopNextButton.Clicked()) {
            if (usingSteamList) {
                if (steamPage < steamPages) { StartSteamQuery(steamListName, steamPage + 1); BuildWorkshopList(); }
            } else if (workshopPage + 1 < workshopPages) {
                workshopPage++;
                BuildWorkshopList();
            }
        }
        for (uint i = 0; i < pickerButtons.length(); i++) {
            if (pickerButtons[i].Clicked()) {
                string id = pickerIds[i];
                string title = i < pickerTitles.length() ? pickerTitles[i] : "";
                SelectWorkshopById(id, title);
                workshopWindow.visible = false;
                window.visible = true;
                break;
            }
        }
    }

    if (voteWindow.visible) {
        int n = CandCount();
        for (int i = 0; i < 3; i++) {
            if (voteButtons[i].Clicked() && i < n) {
                if (Hosting()) {
                    if (hostVoteIdx < 0) {
                        hostVoteIdx = i;
                        HostRecordVote(Together::OwnId(), i);
                    }
                } else {
                    string nonce = VoteNonce();
                    if (myVoteIndex < 0) {
                        myVoteIndex = i;
                        pendingVoteMsg = LOBBY_MARK + "|V|" + nonce + "|" + i;
                    }
                }
            }
        }
        if (voteEndButton.Clicked() && Hosting()) FinishVote();
    }

    if (resultsWindow.visible) {
        if (Hosting()) {
            if (resultsReplayButton.Clicked() && hostMode == MODE_COMPETITIVE) {
                if (!AllBlobsReady() && now - resultsAt < 8.0) {
                    Notice("Still receiving best-run replays (" + BlobsReady() + "/" + BlobsExpected() + ")...");
                } else if (BlobsExpected() == 0) {
                    Notice("No finished runs to preview.");
                } else {
                    SetHostMatch("replay");
                }
            }
            if (resultsVoteButton.Clicked()) OpenVote();
            if (resultsNextButton.Clicked() && hostMode == MODE_ELIMINATION) {
                HostStart();
            }
            if (resultsBackButton.Clicked()) {
                hostMatch = "idle";
                hostPhase = "lobby";
                hostNonce = "";
                hostRound = 0;
                hostElimRoundDone = false;
                localPhase = PHASE_LOBBY;
                localRoundStatus = 0;
                localElimOut = false;
                localBest = -1;
                matchRunning = false;
                ResetSyncState();
                for (uint i = 0; i < ghosts.length(); i++) { ghosts[i].elimOut = false; ghosts[i].roundStatus = 0; ghosts[i].bestTime = 0; }
                PublishPhase("lobby", "");
                PublishMatch();
                Together::SetLobbyData("fg_nonce", "");
                PublishVote();
                Notice("Back in lobby.");
                window.visible = true;
            }
        }
    }
    if (forceStartButton.Clicked() && Hosting() && hostMatch == "pending" && !hostSyncActive) HostBeginSyncStart();
    if (readyButton.Clicked() && readyWindow.visible) MarkLocalReady();
    if (rosterChanged) lastRosterAt = -100;
}

void HandleGlobalTimers(double now) {
    string inv = Together::TakeInvite();
    if (inv != "" && !InLobby()) {
        Together::JoinLobby(inv);
        Notice("Joining invited lobby...");
    }
    if (foundStartedAt >= 0 && !Together::Searching()) {
        foundStartedAt = -1;
        foundIds.resize(0);
        foundLabels.resize(0);
        int n = Together::FoundCount();
        for (int i = 0; i < n; i++) {
            if (Together::FoundData(i, "fg") != "1") continue;
            string id = Together::FoundId(i);
            if (id == "") continue;
            string h = Together::FoundData(i, "fg_host");
            if (h == "") h = "Friend";
            string tr = Together::FoundData(i, "fg_name");
            if (tr == "") tr = "no track yet";
            foundIds.insertLast(id);
            foundLabels.insertLast(Shorten(h + " - " + tr, 36));
            uint slot = foundIds.length() - 1;
            if (slot < foundButtons.length()) foundButtons[slot].label = foundLabels[slot];
            if (foundIds.length() >= uint(MAX_FOUND)) break;
        }
        if (foundIds.length() == 0) Notice("No joinable Ballest Live lobbies found.");
        else Notice("Found " + int(foundIds.length()) + " joinable lobby(s).");
    }
    if (pendingWorkshopQuery >= 0) {
        string st = Workshop::State(pendingWorkshopQuery);
        if (st == "done") {
            if (Workshop::Count(pendingWorkshopQuery) > 0) {
                string t = Workshop::Title(pendingWorkshopId);
                if (t != "" && Hosting() && selKind == "workshop" && selId == pendingWorkshopId) {
                    selName = t;
                    PublishTrack();
                }
            }
            pendingWorkshopQuery = -1;
        } else if (st.findFirst("error") == 0) {
            pendingWorkshopQuery = -1;
        }
    }
    if (steamQuery >= 0 && workshopWindow.visible) {
        string st = Workshop::State(steamQuery);
        if (st == "done") {
            int q = steamQuery;
            steamQuery = -1;
            int cnt = Workshop::Count(q);
            int total = Workshop::Total(q);
            if (cnt == 0 && total == 0 && fallbackIndex < 2) {
                fallbackIndex++;
                StartSteamQuery(FallbackListName(fallbackIndex), 1);
                BuildWorkshopList();
                return;
            }
            steamIds.resize(0);
            steamTitles.resize(0);
            for (int i = 0; i < cnt; i++) {
                string id = Workshop::Id(q, i);
                string title = Workshop::Title(id);
                if (title == "") title = "Workshop " + id;
                steamIds.insertLast(id);
                steamTitles.insertLast(title);
            }
            steamTotal = total > 0 ? total : cnt;
            steamPages = (steamTotal + WORKSHOP_PAGE_SIZE - 1) / WORKSHOP_PAGE_SIZE;
            if (steamPages < 1) steamPages = 1;
            if (steamPage > steamPages) steamPage = steamPages;
            BuildWorkshopList();
        } else if (st.findFirst("error") == 0) {
            steamQuery = -1;
            if (fallbackIndex < 2) {
                fallbackIndex++;
                StartSteamQuery(FallbackListName(fallbackIndex), 1);
            }
            BuildWorkshopList();
        }
    }
    if (workshopDetailsQuery >= 0) {
        string st = Workshop::State(workshopDetailsQuery);
        if (st == "done" || st.findFirst("error") == 0) {
            Workshop::Forget(workshopDetailsQuery);
            workshopDetailsQuery = -1;
        }
    }
    if (randomQuery >= 0) {
        string st = Workshop::State(randomQuery);
        if (st == "done") {
            int q = randomQuery;
            randomQuery = -1;
            randomWsIds.resize(0);
            randomWsTitles.resize(0);
            int cnt = Workshop::Count(q);
            for (int i = 0; i < cnt; i++) {
                string id = Workshop::Id(q, i);
                string t = id != "" ? Workshop::Title(id) : "";
                if (id == "" || t == "") continue;
                randomWsIds.insertLast(id);
                randomWsTitles.insertLast(t);
            }
            Workshop::Forget(q);
            randomPoolState = 2;
            PickRandomTrack();
        } else if (st.findFirst("error") == 0) {
            Workshop::Forget(randomQuery);
            randomQuery = -1;
            randomWsIds.resize(0);
            randomWsTitles.resize(0);
            randomPoolState = 2;
            PickRandomTrack();
        }
    }
}

void RefreshWorkshopPreview(double now) {
    int hovered = -1;
    for (uint i = 0; i < pickerButtons.length(); i++) {
        if (pickerButtons[i] !is null && pickerButtons[i].hovered) { hovered = int(i); break; }
    }
    string kind = "";
    string id = "";
    string shownTitle = "";
    string prefix = "Selected: ";
    if (hovered >= 0 && uint(hovered) < pickerIds.length()) {
        kind = "workshop";
        id = pickerIds[hovered];
        shownTitle = hovered < int(pickerTitles.length()) ? pickerTitles[hovered] : ("Workshop " + id);
        prefix = "Hover: ";
    } else if (selKind != "" && selId != "") {
        kind = selKind;
        id = selId;
        shownTitle = selName != "" ? selName : id;
    }
    string label = shownTitle == "" ? "Hover a map to preview it" : prefix + shownTitle;
    if (workshopPreviewText.text != label) workshopPreviewText.text = label;
    string key = kind + ":" + id;
    if (key != workshopPreviewKey) {
        workshopPreviewKey = key;
        workshopPreviewPath = "";
        lastWorkshopPreviewPoll = -100;
    }
    if (id != "" && workshopPreviewPath == "" && now - lastWorkshopPreviewPoll > 0.6) {
        lastWorkshopPreviewPoll = now;
        string p = TrackImagePath(kind, id);
        if (p != "") workshopPreviewPath = p;
    }
    bool have = workshopPreviewPath != "";
    if (have && workshopPreviewImage.path != workshopPreviewPath) workshopPreviewImage.path = workshopPreviewPath;
    if (workshopPreviewImage.visible != have) workshopPreviewImage.visible = have;
}

void RefreshWorkshopHeader() {
    bool steamLoading = usingSteamList && steamQuery >= 0;
    if (workshopSearchInput.visible != (!usingSteamList)) workshopSearchInput.visible = !usingSteamList;
    if (steamLoading) workshopPageText.text = "Loading...";
}

void StyleModeButton(UI::Button@ b, bool active) {
    if (active) Highlight(b);
    else Secondary(b);
}

void UpdateTrackImage(double now) {
    string kind = Hosting() ? selKind : Together::LobbyData("fg_kind");
    string id = Hosting() ? selId : Together::LobbyData("fg_id");
    if (!InLobby() || kind == "" || id == "") {
        if (trackImage.visible) trackImage.visible = false;
        return;
    }
    if (kind != imageForKind || id != imageForId) {
        imageForKind = kind;
        imageForId = id;
        imagePath = TrackImagePath(kind, id);
        lastImagePoll = now;
    } else if (imagePath == "" && now - lastImagePoll > 1.2) {
        lastImagePoll = now;
        imagePath = TrackImagePath(kind, id);
    }
    if (imagePath != "") {
        if (trackImage.path != imagePath) trackImage.path = imagePath;
        if (!trackImage.visible) trackImage.visible = true;
    } else if (trackImage.visible) trackImage.visible = false;
}

void RefreshVote(double now) {
    string nonce = VoteNonce();
    int n = CandCount();
    bool rebuild = voteBuiltNonce != nonce;
    if (rebuild) {
        voteBuiltNonce = nonce;
        voteStyledChoice = -2;
        lastVoteImagePoll = -100;
        for (int i = 0; i < 3; i++) {
            if (uint(i) < voteImagePaths.length()) voteImagePaths[i] = "";
            voteImages[i].visible = false;
            bool vis = i < n;
            if (voteButtons[i].visible != vis) voteButtons[i].visible = vis;
            if (vis) {
                string name = CandName(i);
                string label = "Vote: " + Shorten(name, 42);
                voteButtons[i].label = label;
                voteButtons[i].SetTooltip(name);
                voteCountTexts[i].text = VoteCount(i) + " vote(s)";
                voteCountTexts[i].visible = true;
            } else {
                voteCountTexts[i].visible = false;
            }
        }
        voteTitleText.text = "Vote Next Map";
    }
    int chosen = Hosting() ? hostVoteIdx : myVoteIndex;
    if (chosen != voteStyledChoice) {
        voteStyledChoice = chosen;
        for (int i = 0; i < 3; i++) StyleModeButton(voteButtons[i], i == chosen);
    }
    bool pollImages = rebuild || (now - lastVoteImagePoll > 1.0);
    if (pollImages) lastVoteImagePoll = now;
    for (int i = 0; i < n && i < 3; i++) {
        string ct = VoteCount(i) + " vote(s)";
        if (voteCountTexts[i].text != ct) voteCountTexts[i].text = ct;
        if (pollImages) {
            string path = TrackImagePath(CandKind(i), CandId(i));
            if (uint(i) >= voteImagePaths.length()) voteImagePaths.insertLast("");
            if (path != "" && voteImagePaths[i] != path) {
                voteImagePaths[i] = path;
                voteImages[i].path = path;
            }
        }
        bool have = voteImagePaths.length() > uint(i) && voteImagePaths[i] != "";
        if (voteImages[i].visible != have) voteImages[i].visible = have;
    }
    string status = Hosting() ? "Click a map to vote. Voting ends when everyone votes or after 15s." : "Click a map to vote. Waiting for the host to finish voting.";
    if (voteStatusText.text != status) voteStatusText.text = status;
    if (voteEndButton.visible != Hosting()) voteEndButton.visible = Hosting();
}

bool ElimMatchOver(int survivors) {
    if (ActiveRound() >= ActiveRounds()) return true;
    if (memberIds.length() >= 2 && survivors <= 1) return true;
    return false;
}

string CompRankingBody(bool forHud) {
    int count = int(memberIds.length());
    array<string> names;
    array<double> times;
    names.resize(count);
    times.resize(count);
    for (int i = 0; i < count; i++) {
        string id = memberIds[i];
        names[i] = i < int(memberNames.length()) ? memberNames[i] : id;
        if (names[i] == "") names[i] = id;
        times[i] = BestFor(id);
    }
    array<bool> used;
    used.resize(count);
    for (int i = 0; i < count; i++) used[i] = false;
    int limit = forHud ? 8 : count;
    array<string> lines;
    for (int rank = 0; rank < count && int(lines.length()) < limit; rank++) {
        int best = -1;
        for (int i = 0; i < count; i++) {
            if (used[i]) continue;
            if (best < 0) { best = i; continue; }
            double ti = times[i], tb = times[best];
            if (ti > 0 && (tb <= 0 || ti < tb)) best = i;
        }
        if (best < 0) break;
        used[best] = true;
        string line = "";
        if (forHud) {
            string t = times[best] > 0 ? formatFloat(times[best], "", 0, 3) : "-";
            line = names[best] + "   " + t;
        } else if (times[best] > 0) {
            line = "" + (rank + 1) + ". " + names[best] + "   " + formatFloat(times[best], "", 0, 3);
        } else {
            line = "-. " + names[best] + "   DNF";
        }
        lines.insertLast(line);
    }
    string body = "";
    for (uint i = 0; i < lines.length(); i++) body += lines[i] + (i + 1 < lines.length() ? "\n" : "");
    if (forHud && count > limit) body += "\n+" + (count - limit) + " more";
    return body;
}

string BuildResultsText() {
    string mode = ActiveMode();
    int count = int(memberIds.length());
    array<string> names;
    array<double> times;
    array<int> statuses;
    names.resize(count);
    times.resize(count);
    statuses.resize(count);
    for (int i = 0; i < count; i++) {
        string id = memberIds[i];
        names[i] = i < int(memberNames.length()) ? memberNames[i] : id;
        if (names[i] == "") names[i] = id;
        times[i] = BestFor(id);
        statuses[i] = StatusFor(id);
    }
    string result = "";
    if (mode == MODE_ELIMINATION) {
        result = "Round " + ActiveRound() + " / " + ActiveRounds() + "\n";
        for (int i = 0; i < count; i++) {
            string st = "";
            if (statuses[i] == 1) st = "FINISHED  " + formatFloat(times[i], "", 0, 3);
            else if (statuses[i] == 2) st = "OUT";
            else st = "-";
            result += names[i] + "   " + st + (i + 1 < count ? "\n" : "");
        }
        int survivors = 0;
        double winTime = 0;
        string winner = "";
        for (int i = 0; i < count; i++) {
            if (statuses[i] == 1) {
                survivors++;
                if (winTime <= 0 || times[i] < winTime) { winTime = times[i]; winner = names[i]; }
            }
        }
        if (ElimMatchOver(survivors)) {
            result += "\nMatch over";
            if (survivors == 1) result += " - winner: " + winner + " (" + formatFloat(winTime, "", 0, 3) + ")";
            else if (survivors > 1 && winTime > 0) result += " - best time: " + winner + " (" + formatFloat(winTime, "", 0, 3) + ")";
            else result += " - no survivors";
        }
        return result;
    }
    return CompRankingBody(false);
}

void RefreshResults(double now) {
    string mode = ActiveMode();
    string body = BuildResultsText();
    if (resultsBodyText.text != body) resultsBodyText.text = body;
    string title = mode == MODE_ELIMINATION ? "Elimination Results" : "Competitive Results";
    if (resultsTitleText.text != title) resultsTitleText.text = title;
    bool host = Hosting();
    int expected = BlobsExpected();
    int ready = BlobsReady();
    string status = "";
    int alive = 0;
    for (uint i = 0; i < memberIds.length(); i++) if (StatusFor(memberIds[i]) == 1) alive++;
    bool elimMore = false;
    if (mode == MODE_COMPETITIVE) {
        string rep = expected > 0 ? ("Best-run replays: " + ready + "/" + expected + " shared.") : "No finished runs to replay.";
        status = "Time is up! " + rep;
        if (!host) status += " Waiting for the host.";
    } else {
        bool matchOver = ElimMatchOver(alive);
        elimMore = host && !matchOver;
        if (matchOver) status = "Match complete.";
        else if (host) status = "Press Next Round to continue, or Vote Next Map.";
        else status = "Waiting for the host to continue.";
    }
    if (resultsStatusText.text != status) resultsStatusText.text = status;
    bool showReplay = host && mode == MODE_COMPETITIVE;
    if (resultsReplayButton.visible != showReplay) resultsReplayButton.visible = showReplay;
    bool hasPlaylist = playlistId.length() >= 2;
    bool showVote = host && hasPlaylist;
    if (resultsVoteButton.visible != showVote) resultsVoteButton.visible = showVote;
    if (resultsNextButton.visible != elimMore) resultsNextButton.visible = elimMore;
    if (resultsBackButton.visible != host) resultsBackButton.visible = host;
}

void RefreshHud(double now) {
    string mode = ActiveMode();
    string ms = MatchState();
    bool host = Hosting();
    string title = "";
    string body = "";
    if (mode == MODE_COMPETITIVE) {
        int ph = Race::OnTrack() ? Race::Phase() : -1;
        if (ms == "replay") {
            title = "Best Runs Preview";
        } else if (ms == "pending") {
            title = "Competitive   ";
            if (ph == 1) title += "get ready...";
            else if (ph == 2) title += "GO!";
            else if (syncArmed) {
                int s = int(Math::ceil(syncGoAt - now));
                if (s < 1) s = 1;
                title += "starting in " + s + "s";
            } else title += "waiting for Ready (" + ReadyCount() + "/" + ReadyTotal() + ")";
        } else {
            double left = compDeadline - now;
            if (left < 0) left = 0;
            int secs = int(Math::ceil(left));
            int mins = secs / 60;
            int rem = secs % 60;
            string mm = "" + mins;
            string ss = rem < 10 ? "0" + rem : "" + rem;
            title = "Competitive   " + mm + ":" + ss + " left";
            if (ph == 1) title += "   get ready...";
            else if (localBest > 0) title += "   your best " + formatFloat(localBest, "", 0, 3);
            else if (ph == 0) title += "   press Play!";
        }
        body = CompRankingBody(true);
    } else if (mode == MODE_ELIMINATION) {
        title = "Elimination   Round " + ActiveRound() + "/" + ActiveRounds();
        if (ms == "pending") {
            int ph = Race::OnTrack() ? Race::Phase() : -1;
            if (localElimOut) title += "   -   You are OUT (spectating)";
            else if (ph == 1) title += "   get ready...";
            else if (ph == 2) title += "   GO!";
            else if (syncArmed || (host && hostSyncActive)) {
                double at = syncArmed ? syncGoAt : hostGoAt;
                int s = int(Math::ceil(at - now));
                if (s < 1) s = 1;
                title += "   starting in " + s + "s";
            } else title += "   waiting for Ready (" + ReadyCount() + "/" + ReadyTotal() + ")";
        }
        else if (localElimOut) title += "   -   You are OUT (spectating)";
        else if (localRoundStatus == 1) title += "   -   Finished (" + formatFloat(localBest, "", 0, 3) + ")" + (camTargetName != "" ? " - watching " + camTargetName : "");
        int count = int(memberIds.length());
        int shown = 0;
        for (int i = 0; i < count && shown < 8; i++) {
            string id = memberIds[i];
            string nm = i < int(memberNames.length()) ? memberNames[i] : id;
            int st = StatusFor(id);
            string stText = st == 1 ? "FINISHED " + formatFloat(BestFor(id), "", 0, 3) : st == 2 ? "OUT" : "racing";
            body += nm + "   " + stText + (i + 1 < count ? "\n" : "");
            shown++;
        }
        if (count > 8) body += "\n+" + (count - 8) + " more";
    }
    if (hudTitleText.text != title) hudTitleText.text = title;
    if (hudBodyText.text != body) hudBodyText.text = body;
}


void Refresh(double now) {
    bool inLobby = InLobby();
    string state = Together::LobbyState();
    string curPhase = Hosting() ? hostPhase : Together::LobbyData("fg_phase");
    string curKind = Hosting() ? selKind : Together::LobbyData("fg_kind");
    string curId = Hosting() ? selId : Together::LobbyData("fg_id");
    string curName = Hosting() ? selName : Together::LobbyData("fg_name");
    string curNonce = Hosting() ? hostNonce : Together::LobbyData("fg_nonce");
    string mode = ActiveMode();
    string ms = MatchState();
    int round = ActiveRound();

    if (now - lastReplayPoll > 0.4) {
        lastReplayPoll = now;
        UpdateTrackImage(now);
    }

    string title = "Ballest Live";
    string help = "";
    string track = "";
    if (!inLobby) {
        if (state == "creating") help = "Creating Steam lobby...";
        else if (state == "joining") help = "Joining Steam lobby...";
        else if (state.findFirst("error") == 0) help = "Lobby error: " + state;
        else help = "Host a lobby and invite friends or share the code. Anyone with the code can join.";
        track = "No lobby";
    } else {
        title += "   " + lobbyMemberCount + "/" + Together::LobbyMaxPlayers();
        string shown = curName != "" ? curName : curId;
        if (shown == "") track = "Track: waiting for the host to choose";
        else {
            track = "Track: " + shown;
            if (curKind == "workshop") track += "   [workshop]";
            else if (curKind == "official") track += "   [official]";
        }
        if (Hosting()) {
            if (curPhase == "loading") help = "Loading map... waiting for everyone. You can continue without waiting.";
            else if (ms == "pending") help = "Ready check: everyone clicks Ready on the start screen, then a 3s countdown starts the race for everyone together.";
            else if (ms == "running") help = "Match running. Live balls show friends on this track.";
            else if (ms == "results") help = "Results are on screen.";
            else help = "Pick a mode and track, then press Start to pull everyone in.";
        } else {
            string hv = Together::LobbyData("fg_v");
            if (hv != "" && hv != VERSION) help = "Version mismatch: host " + hv + ", you " + VERSION + ".\n";
            if (curPhase == "loading") help += "Host is loading the map...";
            else if (ms == "pending") help += "Ready check: click Ready on the start screen; the race starts together after the host's countdown.";
            else if (ms == "running") help += "Match running on " + (mode == MODE_COMPETITIVE ? "Competitive" : mode == MODE_ELIMINATION ? "Elimination" : "Casual") + ".";
            else if (ms == "results") help += "Results are on screen.";
            else help += "Waiting for the host to choose a track and press Start.";
        }
    }
    if (now < noticeUntil && notice != "") help = notice;
    if (statusText.text != title) statusText.text = title;
    if (detailText.text != help) detailText.text = help;
    if (trackText.text != track) trackText.text = track;
    if (detailText.visible != (help != "")) detailText.visible = help != "";

    if (mode != styledMode) {
        styledMode = mode;
        StyleModeButton(modeCasualButton, mode == MODE_CASUAL);
        StyleModeButton(modeCompButton, mode == MODE_COMPETITIVE);
        StyleModeButton(modeElimButton, mode == MODE_ELIMINATION);
    }
    if (mode == MODE_COMPETITIVE && hostLimit != styledLimit) {
        styledLimit = hostLimit;
        for (uint i = 0; i < limitPresets.length(); i++) StyleModeButton(limitPresets[i], LimitPresetValue(i) == hostLimit);
    }
    if (mode == MODE_ELIMINATION && hostRounds != styledRounds) {
        styledRounds = hostRounds;
        for (uint i = 0; i < roundsPresets.length(); i++) StyleModeButton(roundsPresets[i], RoundsPresetValue(i) == hostRounds);
    }

    if (inLobby && (now - lastRosterAt > 0.2 || rosterChanged)) {
        lastRosterAt = now;
        rosterChanged = false;
        string roster = "";
        for (uint i = 0; i < memberIds.length(); i++) {
            string id = memberIds[i];
            string name = i < memberNames.length() ? memberNames[i] : id;
            if (name == "") name = id;
            string line = (i == 0 ? "HOST   " : "FRIEND ") + name + (id == Together::OwnId() ? " (you)" : "");
            string st = "in lobby";
            if (curPhase == "loading" || curPhase == "playing") {
                if (id == Together::OwnId()) {
                    if (Race::OnTrack()) {
                        st = "in map";
                        if (ms == "running" && mode == MODE_ELIMINATION) st = localRoundStatus == 1 ? "finished" : localRoundStatus == 2 ? "OUT" : "racing";
                        else if (ms == "running" && mode == MODE_COMPETITIVE && localBest > 0) st = "best " + formatFloat(localBest, "", 0, 3);
                    } else if (localPhase == PHASE_LOADING) st = "loading...";
                    else st = "in lobby";
                } else {
                    FriendGhost@ g = FindGhost(id);
                    if (g !is null && curNonce != "" && g.errNonce == curNonce) st = "error: " + Shorten(g.errText, 22);
                    else if (g !is null && g.hasPos && now - g.lastRecv < 3.0 && g.trackHash != "") {
                        if (g.trackHash == myTrackHash && myTrackHash != "") {
                            st = "on this track";
                            if (ms == "running" && mode == MODE_ELIMINATION) st = g.roundStatus == 1 ? "finished" : g.roundStatus == 2 ? "OUT" : "racing";
                            else if (g.cpTotal > 0) st += " (cp " + (g.cp + 1) + "/" + g.cpTotal + ")";
                        } else st = "in map";
                    } else if (curPhase == "loading") st = "loading...";
                    else st = "in lobby";
                }
            }
            roster += line + " - " + st + (i + 1 < memberIds.length() ? "\n" : "");
        }
        if (rosterText.text != roster) rosterText.text = roster;
        rosterText.visible = roster != "";
    } else if (!inLobby && rosterText.visible) {
        rosterText.visible = false;
    }

    string rule = "";
    if (inLobby) {
        if (mode == MODE_COMPETITIVE) {
            int mins = ActiveLimit() / 60;
            rule = "Competitive - time limit: " + mins + " min";
        } else if (mode == MODE_ELIMINATION) {
            rule = "Elimination - rounds: " + ActiveRounds() + (round > 0 ? "   (round " + round + "/" + ActiveRounds() + ")" : "");
        } else rule = "Casual - everyone can reset, finish and roam freely";
    }
    if (ruleText.text != rule) ruleText.text = rule;
    ruleText.visible = rule != "";

    bool trying = state == "creating" || state == "joining";
    bool showJoin = !inLobby && !trying;
    if (createButton.visible != showJoin) createButton.visible = showJoin;
    if (codeInput.visible != showJoin) codeInput.visible = showJoin;
    if (joinButton.visible != showJoin) joinButton.visible = showJoin;
    if (findButton.visible != showJoin) findButton.visible = showJoin;
    bool showFound = showJoin && foundIds.length() > 0 && foundStartedAt < 0;
    for (uint i = 0; i < foundButtons.length(); i++) {
        bool vis = showFound && i < foundIds.length();
        if (foundButtons[i].visible != vis) foundButtons[i].visible = vis;
    }
    bool showInvite = inLobby && Hosting();
    if (inviteButton.visible != showInvite) inviteButton.visible = showInvite;
    if (copyButton.visible != inLobby) copyButton.visible = inLobby;
    if (leaveButton.visible != inLobby) leaveButton.visible = inLobby;
    bool showHost = inLobby && Hosting();
    bool idleOk = hostMatch == "idle" || hostMatch == "results";
    bool showMode = inLobby && idleOk;
    if (modeCasualButton.visible != showMode) modeCasualButton.visible = showMode;
    if (modeCompButton.visible != showMode) modeCompButton.visible = showMode;
    if (modeElimButton.visible != showMode) modeElimButton.visible = showMode;
    bool showCompCtl = showHost && mode == MODE_COMPETITIVE && idleOk;
    bool showElimCtl = showHost && mode == MODE_ELIMINATION && idleOk;
    for (uint i = 0; i < limitPresets.length(); i++) {
        if (limitPresets[i].visible != showCompCtl) limitPresets[i].visible = showCompCtl;
    }
    if (limitInput.visible != showCompCtl) limitInput.visible = showCompCtl;
    if (limitApply.visible != showCompCtl) limitApply.visible = showCompCtl;
    for (uint i = 0; i < roundsPresets.length(); i++) {
        if (roundsPresets[i].visible != showElimCtl) roundsPresets[i].visible = showElimCtl;
    }
    bool showHostTrack = showHost && !Voting() && curPhase != "loading" && hostMatch == "idle";
    if (nextOfficialButton.visible != showHostTrack) nextOfficialButton.visible = showHostTrack;
    if (randomTrackButton.visible != showHostTrack) randomTrackButton.visible = showHostTrack;
    if (randomNewButton.visible != showHostTrack) randomNewButton.visible = showHostTrack;
    if (workshopInput.visible != showHostTrack) workshopInput.visible = showHostTrack;
    if (workshopSelectButton.visible != showHostTrack) workshopSelectButton.visible = showHostTrack;
    if (workshopListButton.visible != showHostTrack) workshopListButton.visible = showHostTrack;
    if (addPlaylistButton.visible != showHostTrack) addPlaylistButton.visible = showHostTrack;
    bool hasPlaylist = playlistId.length() > 0;
    if (clearPlaylistButton.visible != (showHostTrack && hasPlaylist)) clearPlaylistButton.visible = showHostTrack && hasPlaylist;
    bool showVoteBtn = showHostTrack && playlistId.length() >= 2 && curPhase != "loading";
    if (voteButton.visible != showVoteBtn) voteButton.visible = showVoteBtn;
    string plText = "";
    if (hasPlaylist) plText = "Playlist: " + int(playlistId.length()) + " map(s)";
    if (playlistText.text != plText) playlistText.text = plText;
    playlistText.visible = hasPlaylist && inLobby;

    if (!showHost && workshopWindow.visible) workshopWindow.visible = false;
    if (workshopWindow.visible && window.visible) window.visible = false;
    bool showStart = showHost && curPhase != "loading" && !Voting() && hostMatch == "idle";
    if (startButton.visible != showStart) startButton.visible = showStart;
    bool showContinue = showHost && curPhase == "loading" && localPhase == PHASE_PLAYING;
    if (continueButton.visible != showContinue) continueButton.visible = showContinue;
    bool showBack = showHost && curPhase != "lobby" && (mode == MODE_CASUAL || hostMatch == "idle" || hostMatch == "pending" || curPhase == "loading");
    if (backButton.visible != showBack) backButton.visible = showBack;
    bool showEndRound = showHost && mode != MODE_CASUAL && hostMatch == "running";
    if (endRoundButton.visible != showEndRound) endRoundButton.visible = showEndRound;
    if (showEndRound) {
        string endLabel = mode == MODE_ELIMINATION ? "End Round" : "End Match";
        if (endRoundLabel != endLabel) { endRoundLabel = endLabel; endRoundButton.label = endLabel; }
    }

    bool voteVis = inLobby && VoteNonce() != "";
    if (voteWindow.visible != voteVis) voteWindow.visible = voteVis;
    if (voteVis) RefreshVote(now);
    bool resultsVis = inLobby && ms == "results" && !voteVis;
    if (resultsWindow.visible != resultsVis) resultsWindow.visible = resultsVis;
    if (resultsVis) RefreshResults(now);
    RefreshReadyUi(now);
    if ((voteVis || resultsVis || (inLobby && ms == "replay")) && window.visible) window.visible = false;
    bool hudVis = inLobby && Race::OnTrack() &&
        ((mode != MODE_CASUAL && (ms == "pending" || ms == "running")) ||
         (mode == MODE_COMPETITIVE && ms == "replay" && !voteVis && !resultsVis));
    if (hudWindow.visible != hudVis) hudWindow.visible = hudVis;
    if (hudVis) RefreshHud(now);
    if (workshopWindow.visible) {
        RefreshWorkshopHeader();
        RefreshWorkshopPreview(now);
    }
}


void Main() {
    foundButtons.resize(MAX_FOUND);
    limitPresets.resize(4);
    roundsPresets.resize(3);
    voteButtons.resize(3);
    voteImages.resize(3);
    voteCountTexts.resize(3);
    labelWindows.resize(MAX_LABELS);
    labelTexts.resize(MAX_LABELS);
    labelColors.resize(MAX_LABELS);
    hostVoteCounts.resize(3);
    for (uint i = 0; i < labelColors.length(); i++) labelColors[i] = -1;
    hostCandKind.resize(0);
    hostCandId.resize(0);
    hostCandName.resize(0);
    for (uint i = 0; i < 3; i++) { hostVoteCounts[i] = 0; voteImagePaths.insertLast(""); }

    @window = UI::CreateWindow();
    StylePanel(window, 0.5f, 0.08f);
    window.movable = true;
    @statusText = window.AddText("Ballest Live", 19);
    statusText.SetColor(0.76f, 1.0f, 0.12f, 1.0f);
    window.AddSpace(0);
    @closeButton = window.AddButton("X");
    closeButton.SetSize(26, 24);
    closeButton.SetCornerRadius(5);
    closeButton.SetTooltip("Close Ballest Live");
    window.NewRow();
    @modeCasualButton = window.AddButton("Casual");
    @modeCompButton = window.AddButton("Competitive");
    @modeElimButton = window.AddButton("Elimination");
    modeCasualButton.SetSize(86, 26);
    modeCompButton.SetSize(112, 26);
    modeElimButton.SetSize(104, 26);
    window.NewRow();
    @trackImage = window.AddImage("", 128.0f, 72.0f);
    trackImage.visible = false;
    @trackText = window.AddText("No lobby", 16);
    trackText.SetWidth(330);
    trackText.SetWrap(true);
    window.NewRow();
    @ruleText = window.AddText("", 15);
    ruleText.SetWidth(480);
    ruleText.SetWrap(true);
    ruleText.visible = false;
    window.NewRow();
    for (uint i = 0; i < limitPresets.length(); i++) {
        @limitPresets[i] = window.AddButton(i == 0 ? "3m" : i == 1 ? "5m" : i == 2 ? "10m" : "15m");
        limitPresets[i].SetSize(42, 24);
        limitPresets[i].visible = false;
    }
    @limitInput = window.AddTextInput(64, "min");
    limitInput.clearOnSubmit = false;
    limitInput.visible = false;
    @limitApply = window.AddButton("Set");
    limitApply.SetSize(40, 24);
    limitApply.visible = false;
    for (uint i = 0; i < roundsPresets.length(); i++) {
        @roundsPresets[i] = window.AddButton(i == 0 ? "3" : i == 1 ? "5" : "7");
        roundsPresets[i].SetSize(36, 26);
        roundsPresets[i].visible = false;
    }
    window.NewRow();
    @rosterText = window.AddText("", 14);
    rosterText.SetWidth(480);
    rosterText.SetWrap(true);
    rosterText.visible = false;
    window.NewRow();
    @addPlaylistButton = window.AddButton("Add to Playlist");
    @playlistText = window.AddText("", 13);
    playlistText.visible = false;
    @voteButton = window.AddButton("Vote Next Map");
    @clearPlaylistButton = window.AddButton("Clear");
    window.NewRow();
    @createButton = window.AddButton("Host Lobby");
    @inviteButton = window.AddButton("Invite Friend");
    @copyButton = window.AddButton("Copy Invite Code");
    @leaveButton = window.AddButton("Leave Lobby");
    window.NewRow();
    @codeInput = window.AddTextInput(230, "FGL1: invite code");
    codeInput.clearOnSubmit = false;
    @joinButton = window.AddButton("Join Lobby");
    window.NewRow();
    @findButton = window.AddButton("Find Friends' Lobbies");
    window.NewRow();
    for (uint i = 0; i < foundButtons.length(); i++) {
        @foundButtons[i] = window.AddButton("");
        foundButtons[i].visible = false;
        window.NewRow();
    }
    @nextOfficialButton = window.AddButton("Next Official Track");
    @workshopInput = window.AddTextInput(230, "workshop id or link");
    workshopInput.clearOnSubmit = false;
    @workshopSelectButton = window.AddButton("Select Workshop");
    window.NewRow();
    @workshopListButton = window.AddButton("Installed Workshop Maps");
    @randomTrackButton = window.AddButton("Random Track");
    @randomNewButton = window.AddButton("Random New Map");
    randomNewButton.SetTooltip("Pick a random workshop map nobody in the lobby has finished");
    window.NewRow();
    @startButton = window.AddButton("Start - Pull Everyone In");
    Highlight(startButton);
    @continueButton = window.AddButton("Continue Without Waiting");
    @backButton = window.AddButton("Return to Lobby");
    @endRoundButton = window.AddButton("End Round");
    window.NewRow();
    showTrails = Storage::Get("trailsOn", "true") != "false";
    trailToggleLabel = showTrails ? "Trails: On" : "Trails: Off";
    @trailToggleButton = window.AddButton(trailToggleLabel);
    trailToggleButton.SetSize(150, 26);
    trailToggleButton.SetTooltip("Show or hide the coloured trails behind friend balls (your own view)");
    if (showTrails) Highlight(trailToggleButton); else Secondary(trailToggleButton);
    window.NewRow();
    @detailText = window.AddText("", 13);
    detailText.SetWidth(480);
    detailText.SetWrap(true);
    window.NewRow();

    @workshopWindow = UI::CreateWindow();
    float screenW = 0, screenH = 0;
    if (!UI::ScreenSize(screenW, screenH)) { screenW = 1920; screenH = 1080; }
    float workshopW = screenW * 0.46f, workshopH = screenH * 0.74f;
    workshopWindow.SetRect((screenW - workshopW) * 0.5f, (screenH - workshopH) * 0.5f, workshopW, workshopH);
    workshopWindow.SetFont(GAME_FONT, "Regular");
    workshopWindow.SetBackground(0.019f, 0.023f, 0.029f, 0.97f);
    workshopWindow.SetPadding(16, 12);
    workshopWindow.SetBlocksClicks(true);
    workshopWindow.movable = true;
    workshopWindow.zOrder = 140;
    workshopWindow.visible = false;
    workshopWindow.StartHeader();
    UI::Text@ workshopTitle = workshopWindow.AddText("Workshop Maps", 22);
    workshopTitle.SetColor(0.76f, 1.0f, 0.12f, 1.0f);
    workshopWindow.AddSpace(16);
    @workshopSearchInput = workshopWindow.AddTextInput(190, "search");
    workshopSearchInput.clearOnSubmit = false;
    @workshopPrevButton = workshopWindow.AddButton("Prev");
    @workshopPageText = workshopWindow.AddText("", 13);
    @workshopNextButton = workshopWindow.AddButton("Next");
    workshopWindow.AddSpace(0);
    @workshopRefreshButton = workshopWindow.AddButton("Refresh");
    @workshopCloseButton = workshopWindow.AddButton("X");
    workshopWindow.NewRow();
    @workshopPreviewImage = workshopWindow.AddImage("", 128.0f, 72.0f);
    workshopPreviewImage.visible = false;
    @workshopPreviewText = workshopWindow.AddText("Hover a map to preview it", 15);
    workshopPreviewText.SetWidth(560);
    workshopPreviewText.SetWrap(true);
    workshopWindow.NewRow();
    workshopView = workshopWindow.StartView();
    workshopWindow.SetScrolling(workshopView, true);

    @voteWindow = UI::CreateWindow();
    StylePanel(voteWindow, 0.5f, 0.5f);
    voteWindow.movable = true;
    voteWindow.SetBlocksClicks(true);
    voteWindow.zOrder = 150;
    voteWindow.visible = false;
    @voteTitleText = voteWindow.AddText("Vote Next Map", 21);
    voteTitleText.SetColor(0.76f, 1.0f, 0.12f, 1.0f);
    voteWindow.NewRow();
    for (uint i = 0; i < 3; i++) {
        @voteImages[i] = voteWindow.AddImage("", 96.0f, 54.0f);
        voteImages[i].visible = false;
        @voteButtons[i] = voteWindow.AddButton("Candidate");
        voteButtons[i].visible = false;
        @voteCountTexts[i] = voteWindow.AddText("0 vote(s)", 14);
        voteCountTexts[i].visible = false;
        voteWindow.NewRow();
    }
    @voteStatusText = voteWindow.AddText("", 13);
    voteStatusText.SetWidth(480);
    voteStatusText.SetWrap(true);
    voteWindow.NewRow();
    @voteEndButton = voteWindow.AddButton("End Vote");
    voteEndButton.visible = false;
    voteWindow.NewRow();

    @resultsWindow = UI::CreateWindow();
    StylePanel(resultsWindow, 0.5f, 0.5f);
    resultsWindow.movable = true;
    resultsWindow.SetBlocksClicks(true);
    resultsWindow.zOrder = 150;
    resultsWindow.visible = false;
    @resultsTitleText = resultsWindow.AddText("Results", 21);
    resultsTitleText.SetColor(0.76f, 1.0f, 0.12f, 1.0f);
    resultsWindow.NewRow();
    @resultsBodyText = resultsWindow.AddText("", 15);
    resultsBodyText.SetWidth(460);
    resultsBodyText.SetWrap(true);
    resultsWindow.NewRow();
    @resultsStatusText = resultsWindow.AddText("", 13);
    resultsStatusText.SetWidth(460);
    resultsStatusText.SetWrap(true);
    resultsWindow.NewRow();
    @resultsReplayButton = resultsWindow.AddButton("Watch Best Runs");
    @resultsVoteButton = resultsWindow.AddButton("Vote Next Map");
    @resultsNextButton = resultsWindow.AddButton("Next Round");
    @resultsBackButton = resultsWindow.AddButton("Back to Lobby");
    resultsWindow.NewRow();

    @hudWindow = UI::CreateWindow();
    StylePanel(hudWindow, 0.02f, 0.03f);
    hudWindow.SetAnchor(0.02f, 0.03f);
    hudWindow.SetPivot(0.0f, 0.0f);
    hudWindow.movable = true;
    hudWindow.SetBackground(0.019f, 0.023f, 0.029f, 0.74f);
    hudWindow.SetPadding(10, 5);
    hudWindow.SetBlocksClicks(false);
    hudWindow.zOrder = 120;
    hudWindow.visible = false;
    @hudTitleText = hudWindow.AddText("", 16);
    hudTitleText.SetColor(0.76f, 1.0f, 0.12f, 1.0f);
    hudWindow.NewRow();
    @hudBodyText = hudWindow.AddText("", 13);
    hudBodyText.SetWidth(360);
    hudBodyText.SetWrap(true);
    hudWindow.NewRow();

    @readyWindow = UI::CreateWindow();
    StylePanel(readyWindow, 0.5f, 0.62f);
    readyWindow.movable = true;
    readyWindow.SetBlocksClicks(true);
    readyWindow.zOrder = 145;
    readyWindow.visible = false;
    @readyTitleText = readyWindow.AddText("Ready Up", 20);
    readyTitleText.SetColor(0.76f, 1.0f, 0.12f, 1.0f);
    readyWindow.NewRow();
    @readyStatusText = readyWindow.AddText("", 15);
    readyStatusText.SetWidth(520);
    readyStatusText.SetWrap(true);
    readyWindow.NewRow();
    @readyButton = readyWindow.AddButton("Ready");
    Highlight(readyButton);
    @forceStartButton = readyWindow.AddButton("Start Now");
    readyWindow.NewRow();

    @menuButton = UI::AddMenuButton("ballest live");
    @footerButton = UI::AddFooterButton("ballest live");
    window.visible = false;

    for (uint i = 0; i < labelWindows.length(); i++) {
        UI::Window@ lw = UI::CreateWindow();
        lw.SetFont(GAME_FONT, "Regular");
        lw.SetBackground(0.02f, 0.025f, 0.03f, 0.55f);
        lw.SetCornerRadius(4);
        lw.SetPadding(4, 1);
        lw.SetBlocksClicks(false);
        lw.zOrder = 110;
        lw.visible = false;
        UI::Text@ lt = lw.AddText("", 13);
        lt.SetAlign(1);
        @labelWindows[i] = lw;
        @labelTexts[i] = lt;
    }
    Log::Info("Ballest Live " + VERSION + " ready (host " + Host::Version() + ")");
}

void Update(float dt) {
    double now = Host::Time();
    HandleGlobalTimers(now);
    HandleUiInput(now);
    UpdateLobbyPresence(now);
    ReceiveMessages(now);
    PumpLook(now);
    UpdateTrackCache();
    if (!Hosting()) UpdateFollow();
    UpdateLoading(now);
    CheckHostReady(now);
    SyncMatchState(now);
    UpdateLocalMatch(now);
    UpdateHostMatch(now);
    UpdateElimSpectator();
    UpdateSync(now);
    UpdateVote(now);
    UpdateRandomNew(now);
    PumpBlob(now);
    UpdateReplay(now);
    if (Hosting() && hostPhase == "playing" && localPhase == PHASE_PLAYING && !Race::OnTrack() && UI::MainMenuShown() && hostMatch == "idle") {
        if (menuExitSince < 0) menuExitSince = now;
        else if (now - menuExitSince > 1.0) {
            menuExitSince = -1;
            localPhase = PHASE_LOBBY;
            hostPhase = "lobby";
            PublishPhase("lobby", "");
            Together::SetLobbyData("fg_nonce", "");
            hostNonce = "";
        }
    } else menuExitSince = -1;
    SendTelemetry(now);
    UpdateGhostVisuals(now);
    UpdateSpectatorCamera(now, dt);
    Refresh(now);
    bool modal = (workshopWindow !is null && workshopWindow.visible) || (voteWindow !is null && voteWindow.visible) ||
                 (resultsWindow !is null && resultsWindow.visible) || (readyWindow !is null && readyWindow.visible);
    UI::SetCursorVisible(window.visible || modal);
}

void OnDisabled() {
    ApplyElimSpectator(false);
    if (holdStartActive) { Race::HoldStart(false); holdStartActive = false; }
    if (readyWindow !is null) readyWindow.visible = false;
    ReleaseSpectatorCamera();
    ClearGhosts();
    StopReplay();
    Draw::Clear();
    if (window !is null) window.visible = false;
    if (workshopWindow !is null) workshopWindow.visible = false;
    if (voteWindow !is null) voteWindow.visible = false;
    if (resultsWindow !is null) resultsWindow.visible = false;
    if (hudWindow !is null) hudWindow.visible = false;
    if (Together::LobbyState() == "in lobby" || Together::LobbyState() == "creating" || Together::LobbyState() == "joining") {
        Together::LeaveLobby();
    }
    UI::SetCursorVisible(false);
}
