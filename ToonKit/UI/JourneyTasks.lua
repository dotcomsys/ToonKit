local addonName, ns = ...
local U,M,J=ns.UI,ns.Main,ns.Journey
function J.FocusObjective(goal,skip)
    local view=J.View();local bundle=view.bundle
    if view.paused or view.approach or not bundle or not goal.id then return end
    local found=false
    for _,g in ipairs(bundle.members) do if g.id==goal.id and not J.GoalDone(g) then found=true;break end end
    if not found then return end
    if skip then view.goal=goal;J.Skip(view,false);return end
    J.focusGoal={route=ns.char.route,index=view.index,id=goal.id}
    J.GoalWaypoint(goal);ns.Emit("STATE_CHANGED")
end
-- One task header with interactive child counters, rather than separate tasks
-- or an opaque concatenated label. Child rows share the parent's frame pool.
function M.RenderTaskMembers(parent,bundle,width,offset,compact,maxHeight,parchment)
    parent.taskRows=parent.taskRows or {}
    for _,row in ipairs(parent.taskRows) do row:Hide() end
    if not bundle then return 0 end
    local y=offset
    local active=1
    for n,goal in ipairs(bundle.members) do
        local row=parent.taskRows[n]
        if not row then
            row=CreateFrame("Button",nil,parent);parent.taskRows[n]=row
            row.rule=row:CreateTexture(nil,"BACKGROUND")
            row.rule:SetPoint("TOPLEFT",0,0);row.rule:SetPoint("TOPRIGHT",0,0);row.rule:SetHeight(1)
            row.rule:SetColorTexture(.68,.48,.24,.30)
            if compact then
                local hover=row:CreateTexture(nil,"HIGHLIGHT")
                hover:SetAllPoints();hover:SetColorTexture(.91,.69,.32,.18)
                row:SetHighlightTexture(hover)
            else
                row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
            end
            row.label=U.Label(row,"",23,-3,width-60,"GameFontHighlight")
            row.counter=U.Label(row,"",0,0,48,"GameFontHighlight")
            row.counter:SetJustifyH("RIGHT");row.counter:SetWordWrap(false)
            row.counter:SetNonSpaceWrap(false)
            if row.counter.SetMaxLines then row.counter:SetMaxLines(1) end
            row.icon=row:CreateTexture(nil,"ARTWORK");row.icon:SetPoint("TOPLEFT",3,-4);row.icon:SetSize(14,14)
            row.skip=CreateFrame("Button",nil,row);row.skip:SetSize(22,22);row.skip:SetPoint("TOPRIGHT",0,0)
            row.skip:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up");row.skip:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight")
            row.mark=row.skip:CreateTexture(nil,"OVERLAY");row.mark:SetAllPoints()
            row:SetScript("OnClick",function(self)
                if self.goal.id then J.FocusObjective(self.goal) else J.GoalWaypoint(self.goal) end
            end)
            row.skip:SetScript("OnClick",function() J.FocusObjective(row.goal,true) end)
        end
        row.goal=goal;local done,evidence=J.GoalDone(goal);local progress=not goal.nativeText and J.Progress(goal)
        if goal==bundle.goal then active=n end
        local text=J.GoalText(goal)
        local have,need
        if progress then have,need=progress:match("^%s*(%d+)%s*/%s*(%d+)") end
        local counter=have and (have.."/"..need)
        if counter then text=text:gsub(" x%d+$","") end
        local rowWidth=width-(compact and 8 or 12)
        local checkSize=compact and 18 or 22
        row.skip:SetSize(checkSize,checkSize)
        local top=compact and 5 or 3
        local labelInset=compact and 28 or 23
        row.counter:ClearAllPoints();row.counter:SetPoint("TOPRIGHT",-checkSize-4,-top)
        row.counter:SetWidth(0);row.counter:SetText(counter or "");row.counter:SetShown(counter~=nil)
        local counterWidth=counter and math.ceil(row.counter:GetStringWidth())+7 or 0
        row.counter:SetWidth(counterWidth)
        row.counter:SetTextColor(done and .65 or 1,done and .65 or .84,done and .61 or .47,1)
        row.label:SetWordWrap(true);row.label:SetNonSpaceWrap(false)
        if row.label.SetMaxLines then row.label:SetMaxLines(0) end
        row.label:ClearAllPoints();row.label:SetPoint("TOPLEFT",labelInset,-top)
        row.label:SetWidth(math.max(1,rowWidth-labelInset-checkSize-8-counterWidth))
        row.label:SetHeight(0);row.label:SetText(text..(progress and not counter and not compact and "  "..progress or ""))
        if goal==bundle.goal and not done then row.label:SetTextColor(1,.84,.47,1)
        else row.label:SetTextColor(done and .52 or .92,done and .55 or .86,done and .49 or .71,1) end
        if parchment then
            row.label:SetTextColor(goal==bundle.goal and .46 or .19,.12,.04)
            row.counter:SetTextColor(.33,.15,.035)
            row.label:SetShadowColor(0,0,0,0);row.counter:SetShadowColor(0,0,0,0)
        end
        local textHeight=math.max(row.label:GetStringHeight(),counter and row.counter:GetStringHeight() or 0)
        row.icon:ClearAllPoints();row.icon:SetPoint("TOPLEFT",3,-top)
        row.icon:SetTexture(M.JourneyIcon(goal,done,evidence))
        row:SetSize(rowWidth,math.max(compact and 24 or 23,math.ceil(textHeight)+(compact and 9 or 7)))
        row.skip:ClearAllPoints();row.skip:SetPoint("TOPRIGHT",0,compact and -3 or 0)
        row:ClearAllPoints();row:SetPoint("TOPLEFT",compact and 8 or 12,-y)
        row.mark:SetTexture(evidence=="skipped" and "Interface\\Buttons\\UI-GroupLoot-Pass-Up" or "Interface\\Buttons\\UI-CheckBox-Check");row.mark:SetShown(done==true)
        row.skip:SetShown(goal.id~=nil);row.skip:SetEnabled(not done and not ns.char.journeyPaused)
        local detail=J.ObjectiveDetail(goal)
        local hints={progress or "",detail.fullSource or detail.source or "",goal.note or "",done and (evidence=="skipped" and "Skipped manually; not completed." or "Completion recorded from quest evidence.") or "Click to follow this objective within the task. Other counters keep tracking."}
        U.Tooltip(row,text,J.NoteLines(text,hints),detail.link,goal.quest)
        U.Tooltip(row.skip,"Skip this objective",{text,"Skips only this objective. Undo restores it; no quest completion is recorded."})
        row:Show();y=y+row:GetHeight()
    end
    if not maxHeight or y-offset<=maxHeight then return y-offset end
    y=offset
    for _,row in ipairs(parent.taskRows) do row:Hide() end
    for i=active,#bundle.members do
        local row=parent.taskRows[i]
        -- The floating guide can grow for the active objective only.
        if i~=active and y-offset+row:GetHeight()>maxHeight then break end
        row:ClearAllPoints();row:SetPoint("TOPLEFT",8,-y);row:Show()
        y=y+row:GetHeight()
    end
    return y-offset,true
end
