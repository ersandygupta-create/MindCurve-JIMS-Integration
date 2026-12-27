codeunit 50101 "E3 Reversal Silent Context"
{
    SingleInstance = true;

    var
        TempCapturedReversalEntry: Record "Reversal Entry" temporary;
        SilentMode: Boolean;
        CapturedEntries: Boolean;
        BeforeReverseFired: Boolean;
        AfterInsertFired: Boolean;

    procedure SetSilentMode(EnableSilent: Boolean)
    begin
        SilentMode := EnableSilent;
        if EnableSilent then
            ResetState();
    end;

    procedure IsSilentMode(): Boolean
    begin
        exit(SilentMode);
    end;

    procedure HasCapturedEntries(): Boolean
    begin
        exit(CapturedEntries);
    end;

    procedure WasBeforeReverseFired(): Boolean
    begin
        exit(BeforeReverseFired);
    end;

    procedure WasAfterInsertFired(): Boolean
    begin
        exit(AfterInsertFired);
    end;

    procedure GetCapturedEntries(var TargetTempReversalEntry: Record "Reversal Entry" temporary)
    begin
        TargetTempReversalEntry.Reset();
        TargetTempReversalEntry.DeleteAll();

        TempCapturedReversalEntry.Reset();
        if TempCapturedReversalEntry.FindSet() then
            repeat
                TargetTempReversalEntry := TempCapturedReversalEntry;
                if not TargetTempReversalEntry.Insert() then
                    TargetTempReversalEntry.Modify();
            until TempCapturedReversalEntry.Next() = 0;
    end;

    procedure ClearCapturedEntries()
    begin
        ResetState();
    end;

    local procedure ResetState()
    begin
        TempCapturedReversalEntry.Reset();
        TempCapturedReversalEntry.DeleteAll();
        CapturedEntries := false;
        BeforeReverseFired := false;
        AfterInsertFired := false;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Reversal Entry", 'OnAfterInsertReversalEntry', '', false, false)]
    local procedure HandleOnAfterInsertReversalEntry(
        Number: Integer;
        RevType: Option;
        var NextLineNo: Integer;
        var TempReversalEntry: Record "Reversal Entry" temporary)
    begin
        if not SilentMode then
            exit;

        AfterInsertFired := true;

        TempReversalEntry.Reset();
        if TempReversalEntry.FindSet() then
            repeat
                TempCapturedReversalEntry := TempReversalEntry;
                if not TempCapturedReversalEntry.Insert() then
                    TempCapturedReversalEntry.Modify();
            until TempReversalEntry.Next() = 0;

        CapturedEntries := not TempCapturedReversalEntry.IsEmpty();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Reversal Entry", 'OnBeforeReverseEntries', '', false, false)]
    local procedure HandleOnBeforeReverseEntries(
        Number: Integer;
        RevType: Integer;
        var IsHandled: Boolean;
        HideDialog: Boolean;
        var ReversalEntry: Record "Reversal Entry";
        var HideWarningDialogs: Boolean)
    begin
        if not SilentMode then
            exit;

        BeforeReverseFired := true;
        HideWarningDialogs := true;
        IsHandled := true;
    end;
}
