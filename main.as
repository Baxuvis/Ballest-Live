const string VERSION = "0.2.0";
const string GAME_FONT = "/Game/UI/Fonts/CocogoosePro.CocogoosePro";
const string LOBBY_MARK = "FG1";
const string CODE_PREFIX = "FGL1:";
const double TELEMETRY_INTERVAL = 0.135;
const double MIN_SEND_GAP = 0.125;
const double STALE_SECONDS = 1.8;
const double READY_INTERVAL = 1.8;
const int MAX_LABELS = 12;
const int MAX_FOUND = 3;
const int PHASE_LOBBY = 0;
const int PHASE_LOADING = 1;
const int PHASE_PLAYING = 2;

UI::Window@ window;
UI::FooterButton@ menuButton;
UI::FooterButton@ footerButton;
UI::Text@ statusText;
UI::Text@ rosterText;
UI::Text@ trackText;
UI::Text@ detailText;
UI::Button@ closeButton;
UI::Button@ createButton;
UI::Button@ inviteButton;
UI::Button@ copyButton;
UI::Button@ leaveButton;
UI::TextInput@ codeInput;
UI::Button@ joinButton;
UI::Button@ findButton;
UI::Button@ nextOfficialButton;
UI::TextInput@ workshopInput;
UI::Button@ workshopSelectButton;
UI::Button@ workshopListButton;
UI::Button@ startButton;
UI::Button@ continueButton;
UI::Button@ backButton;
UI::Window@ workshopWindow;
UI::Text@ workshopPageText;
UI::Button@ workshopPrevButton;
UI::Button@ workshopNextButton;
UI::Button@ workshopRefreshButton;
UI::Button@ workshopCloseButton;
int workshopView = -1;
int workshopPage = 0;
int workshopPages = 1;
bool workshopListDirty = true;
array<string> installedIds;
array<string> installedTitles;
array<UI::Button@> pickerButtons;
array<string> pickerIds;
array<string> pickerTitles;
array<UI::Button@> foundButtons;
array<UI::Window@> labelWindows;
array<UI::Text@> labelTexts;
array<int> labelColors;
bool rosterChanged = true;
const int WORKSHOP_PAGE_SIZE = 50;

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
    int ballId = 0;
    int trailId = 0;
    double lastTrail = -100;
    array<double> trail;
    string errNonce = "";
    string errText = "";
    string readyNonce = "";
    string readyHash = "";
    double lastReadyAt = -100;
}

array<FriendGhost@> ghosts;
array<string> memberIds;
array<string> memberNames;
int lobbyMemberCount = 0;

string notice = "";
double noticeUntil = 0;
double lastSendAt = -100;
double lastTelemetryAt = -100;
int telemetrySeq = 0;
double lastRosterAt = -100;
double lastMembersSync = -100;
double lastMembersRefresh = -100;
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
double lastReadySent = -100;
bool errorSent = false;
string followNonce = "";
string lastGuestPhase = "";
string lastGuestNonce = "";

string myTrackKey = "";
string myTrackHash = "";
string lastTrackKey = "";

double foundStartedAt = -1;
array<string> foundIds;
array<string> foundLabels;
int pendingWorkshopQuery = -1;
string pendingWorkshopId = "";
array<string> officialIds;
bool officialLoaded = false;
double menuExitSince = -1;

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

array<string> colorOrder;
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
    g.readyNonce = "";
    g.readyHash = "";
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

void PublishPhase(const string &in phase, const string &in nonce) {
    hostPhase = phase;
    hostNonce = nonce;
    phaseSeenAt = Host::Time();
    if (!Hosting()) return;
    Together::SetLobbyData("fg_phase", phase);
    Together::SetLobbyData("fg_nonce", nonce);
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
        if (selId == "") {
            EnsureOfficial();
            if (officialIds.length() > 0) {
                selKind = "official";
                selId = officialIds[0];
                selName = OfficialLabel(selId);
            }
        }
        hostPhase = Together::LobbyData("fg_phase");
        if (hostPhase == "") hostPhase = "lobby";
        hostNonce = Together::LobbyData("fg_nonce");
        if (hostPhase == "loading") PublishPhase("lobby", "");
        else PublishTrack();
    } else {
        Together::SetLobbyData("fg", "1");
        Together::SetLobbyData("fg_v", VERSION);
        Together::SetLobbyData("fg_host", Together::OwnName());
        if (selId == "") {
            EnsureOfficial();
            if (officialIds.length() > 0) {
                selKind = "official";
                selId = officialIds[0];
                selName = OfficialLabel(selId);
            }
        }
        PublishTrack();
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
        FriendGhost@ g = EnsureGhost(id);
        if (g.name != name) g.name = name;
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

void ClearLobbyRuntime() {
    ClearGhosts();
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
    lastReadySent = -100;
    errorSent = false;
    rosterChanged = true;
}

void UpdateLobbyPresence(double now) {
    string state = Together::LobbyState();
    string lid = state == "in lobby" ? Together::LobbyId() : "";
    if (lid != trackedLobbyId) {
        ClearLobbyRuntime();
        trackedLobbyId = lid;
        lastMembersSync = -100;
        if (lid != "") { noticeUntil = 0; notice = ""; Log::Info("BALLASTLIVE joined lobby " + lid); }
        else Log::Info("BALLASTLIVE left lobby");
    }
    if (InLobby()) {
        EnsureHostData();
        SyncMembers(now);
    }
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

void SelectOfficialNext() {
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

void ClearPickerButtons() {
    pickerButtons.resize(0);
    pickerIds.resize(0);
    pickerTitles.resize(0);
}

void BuildWorkshopList() {
    ClearPickerButtons();
    workshopWindow.ClearView(workshopView);
    workshopWindow.ShowView(workshopView);
    int total = int(installedIds.length());
    if (total == 0) {
        workshopWindow.AddText("No workshop_installed.txt list found.\nRun refresh_workshop_list.ps1 in the plugin folder and press Refresh.", 15);
        workshopWindow.NewRow();
        workshopPageText.text = "0 maps";
        workshopPrevButton.visible = false;
        workshopNextButton.visible = false;
        return;
    }
    workshopPages = (total + WORKSHOP_PAGE_SIZE - 1) / WORKSHOP_PAGE_SIZE;
    if (workshopPage < 0) workshopPage = 0;
    if (workshopPage >= workshopPages) workshopPage = workshopPages - 1;
    int start = workshopPage * WORKSHOP_PAGE_SIZE;
    int end = start + WORKSHOP_PAGE_SIZE;
    if (end > total) end = total;
    for (int i = start; i < end; i++) {
        UI::Button@ b = workshopWindow.AddButton(Shorten(installedTitles[i], 64));
        pickerButtons.insertLast(b);
        pickerIds.insertLast(installedIds[i]);
        pickerTitles.insertLast(installedTitles[i]);
        workshopWindow.NewRow();
    }
    workshopPageText.text = "Page " + (workshopPage + 1) + " / " + workshopPages + "  (" + total + " maps)";
    workshopPrevButton.visible = workshopPage > 0;
    workshopNextButton.visible = workshopPage + 1 < workshopPages;
}

void OpenWorkshopPicker() {
    if (!Hosting()) return;
    LoadInstalledList();
    workshopWindow.visible = true;
    workshopPage = 0;
    BuildWorkshopList();
}

void SelectWorkshopById(const string &in id, const string &in title) {
    if (!Hosting()) return;
    selKind = "workshop";
    selId = id;
    selName = title == "" ? ("Workshop " + id) : title;
    PublishTrack();
    Notice("Selected: " + selName);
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

void HostStart() {
    if (!Hosting()) return;
    if (selKind == "" || selId == "") { Notice("Pick a track first."); return; }
    double now = Host::Time();
    string nonce = Data::Digest(Together::OwnId() + "|" + formatFloat(now, "", 0, 3) + "|" + selId).substr(0, 10);
    expectedNonce = nonce;
    expectedKind = selKind;
    expectedId = selId;
    startedAt = now;
    loadingSince = now;
    errorSent = false;
    localPhase = PHASE_LOADING;
    for (uint i = 0; i < ghosts.length(); i++) {
        ghosts[i].errNonce = "";
        ghosts[i].errText = "";
        ghosts[i].readyNonce = "";
        ghosts[i].readyHash = "";
    }
    PublishTrack();
    Together::SetLobbyData("fg_nonce", nonce);
    PublishPhase("loading", nonce);
    Log::Info("BALLASTLIVE host start " + selKind + ":" + selId + " nonce=" + nonce);
    if (!BeginOpenTrack(selKind, selId)) {
        localPhase = PHASE_LOBBY;
        PublishPhase("lobby", "");
        Together::SetLobbyData("fg_nonce", "");
        hostNonce = "";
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
            if (Hosting()) { PublishPhase("lobby", ""); Together::SetLobbyData("fg_nonce", ""); hostNonce = ""; }
            return;
        }
    }
    if (Host::MapNumber() != openingMapNumber && Race::OnTrack() && Race::TrackKey() != "") {
        localPhase = PHASE_PLAYING;
        myTrackKey = Race::TrackKey();
        myTrackHash = TrackHash(myTrackKey);
        lastTelemetryAt = -100;
        lastReadySent = -100;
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
        Log::Info("BALLASTLIVE all players on the map; playing");
    } else if (now - startedAt > 90) {
        PublishPhase("playing", hostNonce);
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

void SendTelemetry(double now) {
    if (!InLobby()) return;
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
    string msg = LOBBY_MARK + "|T|" + telemetrySeq + "|" + myTrackHash + "|" + state + "|" +
        formatFloat(elapsed, "", 0, 2) + "|" +
        formatFloat(x, "", 0, 1) + "|" + formatFloat(y, "", 0, 1) + "|" + formatFloat(z, "", 0, 1) + "|" +
        formatFloat(vx, "", 0, 1) + "|" + formatFloat(vy, "", 0, 1) + "|" + formatFloat(vz, "", 0, 1) + "|" +
        cp + "|" + total;
    if (SendRaw(msg)) {
        telemetrySeq++;
        lastTelemetryAt = now;
    }
}

void HandleTelemetry(FriendGhost@ g, array<string>@ p, double now) {
    if (p.length() != 14) return;
    if (p[3] == "" || p[3].length() > 64) return;
    double x = parseFloat(p[6]), y = parseFloat(p[7]), z = parseFloat(p[8]);
    double vx = parseFloat(p[9]), vy = parseFloat(p[10]), vz = parseFloat(p[11]);
    if (!Finite(x) || !Finite(y) || !Finite(z) || !Finite(vx) || !Finite(vy) || !Finite(vz)) return;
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
    g.hasPos = true;
    g.errNonce = "";
    g.errText = "";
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

void ReceiveMessages(double now) {
    string from, message;
    while (Together::NextPluginMessage(from, message)) {
        if (from == Together::OwnId()) continue;
        array<string>@ p = message.split("|");
        if (p.length() < 2 || p[0] != LOBBY_MARK) continue;
        FriendGhost@ g = EnsureGhost(from);
        g.lastSeen = now;
        if (p[1] == "T" && p.length() == 14) {
            HandleTelemetry(g, p, now);
        } else if (p[1] == "E" && p.length() >= 4) {
            g.errNonce = p[2];
            g.errText = p[3];
        }
    }
}

void UpdateGhostVisuals(double now) {
    int slot = 0;
    for (uint i = 0; i < ghosts.length(); i++) {
        FriendGhost@ g = ghosts[i];
        bool live = myTrackHash != "" && g.hasPos && g.trackHash == myTrackHash && (now - g.lastRecv) <= STALE_SECONDS;
        if (!live) {
            HideGhostShapes(g);
            continue;
        }
        double x, y, z;
        GhostPos(g, now, x, y, z);
        double r, gg, b;
        Palette(g.color, r, gg, b);
        if (g.ballId == 0) g.ballId = Draw::Ball(34.0, float(r), float(gg), float(b), true);
        if (g.ballId != 0) {
            Draw::Move(g.ballId, x, y, z);
            if (!g.showing) Draw::Show(g.ballId, true);
        }
        if (g.trailId != 0 && !g.showing) Draw::Show(g.trailId, true);
        g.showing = true;
        float sx = 0, sy = 0;
        if (Camera::Project(x, y, z + 52.0, sx, sy) && slot < int(labelWindows.length())) {
            UI::Window@ lw = labelWindows[slot];
            UI::Text@ lt = labelTexts[slot];
            if (!lw.visible) lw.visible = true;
            lw.SetRect(float(sx - 90.0), float(sy - 30.0), 180.0f, 24.0f);
            if (lt.text != g.name) lt.text = g.name;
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

void HandleUiInput(double now) {
    if (menuButton.Clicked() || footerButton.Clicked() || Input::Pressed(Input::F7)) {
        window.visible = !window.visible;
        rosterChanged = true;
    }
    if (closeButton.Clicked() && window.visible) {
        window.visible = false;
        rosterChanged = true;
    }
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
    if (nextOfficialButton.Clicked() && Hosting()) SelectOfficialNext();
    if ((workshopSelectButton.Clicked() || workshopInput.Submitted()) && Hosting()) SelectWorkshop();
    if (workshopListButton.Clicked() && Hosting()) OpenWorkshopPicker();
    if (workshopWindow.visible) {
        if (workshopCloseButton.Clicked()) workshopWindow.visible = false;
        if (workshopRefreshButton.Clicked()) {
            LoadInstalledList();
            workshopPage = 0;
            BuildWorkshopList();
            Notice("Reloaded installed workshop list (" + int(installedIds.length()) + " maps).");
        }
        if (workshopPrevButton.Clicked() && workshopPage > 0) {
            workshopPage--;
            BuildWorkshopList();
        }
        if (workshopNextButton.Clicked() && workshopPage + 1 < workshopPages) {
            workshopPage++;
            BuildWorkshopList();
        }
        for (uint i = 0; i < pickerButtons.length(); i++) {
            if (pickerButtons[i].Clicked()) {
                string id = pickerIds[i];
                string title = i < pickerTitles.length() ? pickerTitles[i] : "";
                SelectWorkshopById(id, title);
                workshopWindow.visible = false;
                break;
            }
        }
    }
    if (startButton.Clicked() && Hosting()) HostStart();
    if (continueButton.Clicked() && Hosting() && hostPhase == "loading") {
        PublishPhase("playing", hostNonce);
        Notice("Continuing; friends still loading can still join.");
    }
    if (backButton.Clicked() && Hosting() && hostPhase != "lobby") {
        localPhase = PHASE_LOBBY;
        PublishPhase("lobby", "");
        Together::SetLobbyData("fg_nonce", "");
        hostNonce = "";
        Notice("Back in lobby. Pick a track and press Start when ready.");
    }
    if (rosterChanged) lastRosterAt = -100;
}

void Refresh(double now) {
    bool inLobby = InLobby();
    string state = Together::LobbyState();
    string curPhase = Hosting() ? hostPhase : Together::LobbyData("fg_phase");
    string curKind = Hosting() ? selKind : Together::LobbyData("fg_kind");
    string curId = Hosting() ? selId : Together::LobbyData("fg_id");
    string curName = Hosting() ? selName : Together::LobbyData("fg_name");
    string curNonce = Hosting() ? hostNonce : Together::LobbyData("fg_nonce");

    string title = "Ballest Live";
    string help = "";
    string track = "";
    if (!inLobby) {
        if (state == "creating") help = "Creating Steam lobby...";
        else if (state == "joining") help = "Joining Steam lobby...";
        else if (state.findFirst("error") == 0) help = "Lobby error: " + state;
        else help = "Host a lobby and invite Steam friends, or join with a code or the friends' lobby list.";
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
            else if (curPhase == "playing") help = "Live! Friends on this track show as glowing balls. Pick another track and press Start to pull everyone again.";
            else help = "Pick an official or workshop track, then press Start to pull everyone in.";
        } else {
            string hv = Together::LobbyData("fg_v");
            if (hv != "" && hv != VERSION) help = "Version mismatch: host " + hv + ", you " + VERSION + ".\n";
            if (curPhase == "loading") help += "Host is loading the map...";
            else if (curPhase == "playing") help += "Live on the host's track! Friends on the same track appear as glowing balls.";
            else help += "Waiting for the host to choose a track and press Start.";
        }
    }
    if (now < noticeUntil && notice != "") help = notice;
    if (statusText.text != title) statusText.text = title;
    if (detailText.text != help) detailText.text = help;
    if (trackText.text != track) trackText.text = track;
    if (detailText.visible != (help != "")) detailText.visible = help != "";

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
                    if (Race::OnTrack()) st = "in map";
                    else if (localPhase == PHASE_LOADING) st = "loading...";
                    else st = "in lobby";
                } else {
                    FriendGhost@ g = FindGhost(id);
                    if (g !is null && curNonce != "" && g.errNonce == curNonce) st = "error: " + Shorten(g.errText, 22);
                    else if (g !is null && g.hasPos && now - g.lastRecv < 3.0 && g.trackHash != "") {
                        if (g.trackHash == myTrackHash && myTrackHash != "") {
                            st = "on this track";
                            if (g.cpTotal > 0) st += " (cp " + (g.cp + 1) + "/" + g.cpTotal + ")";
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
    if (nextOfficialButton.visible != showHost) nextOfficialButton.visible = showHost;
    if (workshopInput.visible != showHost) workshopInput.visible = showHost;
    if (workshopSelectButton.visible != showHost) workshopSelectButton.visible = showHost;
    if (workshopListButton.visible != showHost) workshopListButton.visible = showHost;
    if (!showHost && workshopWindow.visible) workshopWindow.visible = false;
    bool showStart = showHost && curPhase != "loading";
    if (startButton.visible != showStart) startButton.visible = showStart;
    bool showContinue = showHost && curPhase == "loading" && localPhase == PHASE_PLAYING;
    if (continueButton.visible != showContinue) continueButton.visible = showContinue;
    bool showBack = showHost && curPhase != "lobby";
    if (backButton.visible != showBack) backButton.visible = showBack;
}

void Main() {
    foundButtons.resize(MAX_FOUND);
    labelWindows.resize(MAX_LABELS);
    labelTexts.resize(MAX_LABELS);
    labelColors.resize(MAX_LABELS);
    for (uint i = 0; i < labelColors.length(); i++) labelColors[i] = -1;

    @window = UI::CreateWindow();
    StylePanel(window, 0.5f, 0.08f);
    @statusText = window.AddText("Ballest Live", 19);
    statusText.SetColor(0.76f, 1.0f, 0.12f, 1.0f);
    window.AddSpace(0);
    @closeButton = window.AddButton("X");
    closeButton.SetSize(26, 24);
    closeButton.SetCornerRadius(5);
    closeButton.SetTooltip("Close Ballest Live");
    window.NewRow();
    @rosterText = window.AddText("", 14);
    rosterText.SetWidth(480);
    rosterText.SetWrap(true);
    rosterText.visible = false;
    window.NewRow();
    @trackText = window.AddText("No lobby", 16);
    trackText.SetWidth(480);
    trackText.SetWrap(true);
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
    window.NewRow();
    @startButton = window.AddButton("Start - Pull Everyone In");
    Highlight(startButton);
    @continueButton = window.AddButton("Continue Without Waiting");
    @backButton = window.AddButton("Return to Lobby");
    window.NewRow();
    @detailText = window.AddText("", 13);
    detailText.SetWidth(480);
    detailText.SetWrap(true);
    window.NewRow();

    @workshopWindow = UI::CreateWindow();
    workshopWindow.SetScreenSize(0.42f, 0.74f);
    workshopWindow.SetFont(GAME_FONT, "Regular");
    workshopWindow.SetBackground(0.019f, 0.023f, 0.029f, 0.97f);
    workshopWindow.SetBlocksClicks(true);
    workshopWindow.zOrder = 140;
    workshopWindow.visible = false;
    workshopWindow.StartHeader();
    UI::Text@ workshopTitle = workshopWindow.AddText("Installed Workshop Maps", 22);
    workshopTitle.SetColor(0.76f, 1.0f, 0.12f, 1.0f);
    workshopWindow.AddSpace(20);
    @workshopPrevButton = workshopWindow.AddButton("Prev");
    @workshopPageText = workshopWindow.AddText("", 13);
    @workshopNextButton = workshopWindow.AddButton("Next");
    workshopWindow.AddSpace(0);
    @workshopRefreshButton = workshopWindow.AddButton("Refresh");
    @workshopCloseButton = workshopWindow.AddButton("X");
    workshopView = workshopWindow.StartView();
    workshopWindow.SetScrolling(workshopView, true);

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
    UpdateTrackCache();
    if (!Hosting()) UpdateFollow();
    UpdateLoading(now);
    CheckHostReady(now);
    if (Hosting() && hostPhase == "playing" && localPhase == PHASE_PLAYING && !Race::OnTrack() && UI::MainMenuShown()) {
        if (menuExitSince < 0) menuExitSince = now;
        else if (now - menuExitSince > 1.0) {
            menuExitSince = -1;
            localPhase = PHASE_LOBBY;
            PublishPhase("lobby", "");
            Together::SetLobbyData("fg_nonce", "");
            hostNonce = "";
        }
    } else menuExitSince = -1;
    SendTelemetry(now);
    UpdateGhostVisuals(now);
    Refresh(now);
    UI::SetCursorVisible(window.visible || workshopWindow.visible);
}

void OnDisabled() {
    ClearGhosts();
    Draw::Clear();
    if (workshopWindow !is null) workshopWindow.visible = false;
    if (Together::LobbyState() == "in lobby" || Together::LobbyState() == "creating" || Together::LobbyState() == "joining") {
        Together::LeaveLobby();
    }
    UI::SetCursorVisible(false);
}
