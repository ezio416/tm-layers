const string  PLUGIN_COLOR = "\\$f0a";
const string  PLUGIN_ICON  = Icons::Code;
Meta::Plugin@ PLUGIN_META  = Meta::ExecutingPlugin();
const string  PLUGIN_TITLE = PLUGIN_COLOR + PLUGIN_ICON + "\\$g " + PLUGIN_META.Name;

void Main() {
    ;
}

void Render() {
    if (false
        or !S_Enabled
        or (true
            and S_HideWithGame
            and !UI::IsGameUIVisible()
        )
        or (true
            and S_HideWithOP
            and !UI::IsOverlayShown()
        )
    ) {
        return;
    }

    if (UI::Begin(PLUGIN_TITLE + "###main-" + PLUGIN_META.ID, S_Enabled)) {
        RenderWindow();
    }
    UI::End();
}

void RenderMenu() {
    if (UI::MenuItem(PLUGIN_TITLE, "", S_Enabled)) {
        S_Enabled = !S_Enabled;
    }
}

void RenderWindow() {
    auto App = cast<CTrackMania>(GetApp());
    auto Network = cast<CTrackManiaNetwork>(App.Network);
    CGameManiaAppPlayground@ CMAP = Network.ClientManiaAppPlayground;

    if (true
        and App.CurrentPlayground !is null
        and CMAP !is null
    ) {
        UI::SeparatorText("Playground (App.Network.ClientManiaAppPlayground.UILayers)");

        if (UI::BeginChild("##child-pg")) {
            for (uint i = 0; i < CMAP.UILayers.Length; i++) {
                RenderLayer(CMAP.UILayers[i], i);
            }

            UI::EndChild();
        }
    }
}

void RenderControl(CGameManialinkControl@ Control, const uint index, const string&in name = "") {
    if (Control is null) {
        UI::BeginDisabled();
        if (UI::TreeNode(
            Text::Format("\\$f00%03d: null control" + (name.Length > 0 ? ": " + name : ""), index),
            UI::TreeNodeFlags::Framed
        )) {
            UI::TreePop();
        }
        UI::EndDisabled();

        return;
    }

    UI::PushID(Control);
    Control.Visible = UI::Checkbox("", Control.Visible);
    UI::PopID();
    UI::SameLine();

    auto Frame = cast<CGameManialinkFrame>(Control);
    if (Frame !is null) {
        RenderFrame(Frame, index, name);
        return;
    }

    auto Label = cast<CGameManialinkLabel>(Control);
    if (Label !is null) {
        RenderLabel(Label, index);
        return;
    }

    auto Quad = cast<CGameManialinkQuad>(Control);
    if (Quad !is null) {
        RenderQuad(Quad, index, name);
        return;
    }

    UI::Text(Text::Format("\\$fa0%03d: unhandled control type" + (name.Length > 0 ? ": " + name : ""), index));
}

void RenderFrame(CGameManialinkFrame@ Frame, const uint index, const string&in name = "") {
    UI::PushID(Frame);

    if (UI::TreeNode(
        Text::Format("%03d: " + (name.Length > 0 ? name : Frame.ControlId) + " (" + Frame.Controls.Length + ")", index),
        UI::TreeNodeFlags::Framed
    )) {
        for (uint i = 0; i < Frame.Controls.Length; i++) {
            RenderControl(Frame.Controls[i], i);
        }

        UI::TreePop();
    }

    UI::PopID();
}

void RenderLabel(CGameManialinkLabel@ Label, const uint index) {
    UI::Text(Text::Format("%03d: " + Label.Value, index));
}

void RenderQuad(CGameManialinkQuad@ Quad, const uint index, const string&in name = "") {
    UI::Text(Text::Format("%03d: " + (name.Length > 0 ? name + ": " : "") + "\\$0f0" + Quad.ImageUrl, index));
}

void RenderLayer(CGameUILayer@ Layer, const uint index) {
    if (Layer is null) {
        UI::BeginDisabled();
        if (UI::TreeNode(Text::Format("\\$f00%03d: null layer", index), UI::TreeNodeFlags::Framed)) {
            UI::TreePop();
        }
        UI::EndDisabled();

        return;
    }

    if (false
        or Layer.LocalPage is null
        or Layer.ManialinkPageUtf8.Length == 0
    ) {
        UI::BeginDisabled();
        if (UI::TreeNode(Text::Format("\\$f00%03d: null/missing page", index), UI::TreeNodeFlags::Framed)) {
            UI::TreePop();
        }
        UI::EndDisabled();

        return;
    }

    const int start = Layer.ManialinkPageUtf8.IndexOf("<");
    const int end = Layer.ManialinkPageUtf8.IndexOf(">");
    if (false
        or start == -1
        or end == -1
        or end <= start + 1
    ) {
        UI::BeginDisabled();
        if (UI::TreeNode(Text::Format("\\$f00%03d: bad/missing page header", index), UI::TreeNodeFlags::Framed)) {
            UI::TreePop();
        }
        UI::EndDisabled();

        return;
    }

    UI::PushID(Layer);

    const string header = Layer.ManialinkPageUtf8.SubStr(start + 1, end - start - 1);
    string pageName;
    try {
        pageName = header.Split('name="')[1].Split('"')[0];
    } catch {
        UI::BeginDisabled();
        if (UI::TreeNode(Text::Format("\\$f00%03d: bad/missing page name", index), UI::TreeNodeFlags::Framed)) {
            UI::TreePop();
        }
        UI::EndDisabled();

        return;
    }

    if (UI::TreeNode(Text::Format("%03d: " + pageName, index), UI::TreeNodeFlags::Framed)) {
        RenderControl(Layer.LocalPage.MainFrame, 0, "MainFrame");
        UI::TreePop();
    }

    UI::PopID();
}
