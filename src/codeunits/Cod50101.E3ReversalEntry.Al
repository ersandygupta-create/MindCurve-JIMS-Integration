codeunit 50101 "E3 Reversal Silent Context"
{
    SingleInstance = true;

    var
        TempCapturedReversalEntry: Record "Reversal Entry" temporary;
        SilentMode: Boolean;
        CapturedEntries: Boolean;

    procedure SetSilentMode(EnableSilent: Boolean)
    begin
        SilentMode := EnableSilent;
        if EnableSilent then begin
            TempCapturedReversalEntry.Reset();
            TempCapturedReversalEntry.DeleteAll();
            CapturedEntries := false;
        end;
    end;

    procedure IsSilentMode(): Boolean
    begin
        exit(SilentMode);
    end;

    procedure HasCapturedEntries(): Boolean
    begin
        exit(CapturedEntries);
    end;

    procedure GetCapturedEntries(var TargetTempReversalEntry: Record "Reversal Entry" temporary)
    begin
        TargetTempReversalEntry.Reset();
        TargetTempReversalEntry.DeleteAll();

        TempCapturedReversalEntry.Reset();
        if TempCapturedReversalEntry.FindSet() then
            repeat
                TargetTempReversalEntry := TempCapturedReversalEntry;
                TargetTempReversalEntry.Insert();
            until TempCapturedReversalEntry.Next() = 0;
    end;

    procedure ClearCapturedEntries()
    begin
        TempCapturedReversalEntry.Reset();
        TempCapturedReversalEntry.DeleteAll();
        CapturedEntries := false;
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

        TempCapturedReversalEntry.Reset();
        TempCapturedReversalEntry.DeleteAll();

        TempReversalEntry.Reset();
        if TempReversalEntry.FindSet() then
            repeat
                TempCapturedReversalEntry := TempReversalEntry;
                TempCapturedReversalEntry.Insert();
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

        HideWarningDialogs := true;
        IsHandled := true;
    end;
}
