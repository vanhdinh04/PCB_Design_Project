{ ESP32 DevKit - placement script. Board 28.33 x 51.45 mm, origin = bottom-left corner }
Var
  Board : IPCB_Board;
  OX, OY : TCoord;

Function MM(v : Double) : TCoord;
Begin
  Result := MMsToCoord(v);
End;

Function FindComp(Des : String) : IPCB_Component;
Begin
  Result := Board.GetPcbComponentByRefDes(Des);
End;

Procedure PadBox(Comp : IPCB_Component; PadName : String; Var cx : TCoord; Var cy : TCoord);
Var
  Iter : IPCB_GroupIterator;
  Pad  : IPCB_Pad;
  minX, minY, maxX, maxY : TCoord;
  n : Integer;
Begin
  minX := 2147483647; minY := 2147483647; maxX := -2147483647; maxY := -2147483647; n := 0;
  Iter := Comp.GroupIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(ePadObject));
  Pad := Iter.FirstPCBObject;
  While Pad <> Nil Do
  Begin
    If (PadName = '') Or (Pad.Name = PadName) Then
    Begin
      If Pad.x < minX Then minX := Pad.x;
      If Pad.x > maxX Then maxX := Pad.x;
      If Pad.y < minY Then minY := Pad.y;
      If Pad.y > maxY Then maxY := Pad.y;
      Inc(n);
    End;
    Pad := Iter.NextPCBObject;
  End;
  Comp.GroupIterator_Destroy(Iter);
  If n = 0 Then
  Begin
    cx := Comp.x; cy := Comp.y;
  End
  Else
  Begin
    cx := (minX + maxX) div 2;
    cy := (minY + maxY) div 2;
  End;
End;

Procedure Place(Des : String; PadName : String; X, Y, Rot : Double; Bottom : Boolean);
Var
  Comp : IPCB_Component;
  cx, cy : TCoord;
Begin
  Comp := FindComp(Des);
  If Comp = Nil Then
  Begin
    If Des = 'BOOT' Then Comp := FindComp('FLASH');
    If Comp = Nil Then
    Begin
      ShowMessage('Khong tim thay linh kien: ' + Des);
      Exit;
    End;
  End;
  PCBServer.SendMessageToRobots(Comp.I_ObjectAddress, c_Broadcast, PCBM_BeginModify, c_NoEventData);
  If Bottom Then
  Begin
    If Comp.Layer <> eBottomLayer Then Comp.Layer := eBottomLayer;
  End
  Else
  Begin
    If Comp.Layer <> eTopLayer Then Comp.Layer := eTopLayer;
  End;
  Comp.Rotation := Rot;
  PadBox(Comp, PadName, cx, cy);
  Comp.MoveByXY(OX + MM(X) - cx, OY + MM(Y) - cy);
  PCBServer.SendMessageToRobots(Comp.I_ObjectAddress, c_Broadcast, PCBM_EndModify, c_NoEventData);
End;

Procedure AddLine(x1, y1, x2, y2 : Double);
Var T : IPCB_Track;
Begin
  T := PCBServer.PCBObjectFactory(eTrackObject, eNoDimension, eCreate_Default);
  T.x1 := OX + MM(x1); T.y1 := OY + MM(y1);
  T.x2 := OX + MM(x2); T.y2 := OY + MM(y2);
  T.Layer := eMechanical1;
  T.Width := MM(0.1);
  Board.AddPCBObject(T);
  PCBServer.SendMessageToRobots(Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, T.I_ObjectAddress);
End;

Procedure AddHole(Name : String; X, Y : Double);
Var P : IPCB_Pad;
Begin
  P := PCBServer.PCBObjectFactory(ePadObject, eNoDimension, eCreate_Default);
  P.Mode := ePadMode_Simple;
  P.X := OX + MM(X);
  P.Y := OY + MM(Y);
  P.TopShape := eRounded;
  P.TopXSize := MM(2.5);
  P.TopYSize := MM(2.5);
  P.HoleSize := MM(2.5);
  P.Plated := False;
  P.Layer := eMultiLayer;
  P.Name := Name;
  Board.AddPCBObject(P);
  PCBServer.SendMessageToRobots(Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, P.I_ObjectAddress);
End;

Procedure SetBoardShape(W, H : Double);
Var
  BO : IPCB_BoardOutline;
  S : TPolySegment;
Begin
  BO := Board.BoardOutline;
  PCBServer.SendMessageToRobots(BO.I_ObjectAddress, c_Broadcast, PCBM_BeginModify, c_NoEventData);
  BO.PointCount := 4;
  S := TPolySegment;
  S.Kind := ePolySegmentLine; S.vx := OX;          S.vy := OY;          BO.Segments[0] := S;
  S := TPolySegment;
  S.Kind := ePolySegmentLine; S.vx := OX + MM(W);  S.vy := OY;          BO.Segments[1] := S;
  S := TPolySegment;
  S.Kind := ePolySegmentLine; S.vx := OX + MM(W);  S.vy := OY + MM(H);  BO.Segments[2] := S;
  S := TPolySegment;
  S.Kind := ePolySegmentLine; S.vx := OX;          S.vy := OY + MM(H);  BO.Segments[3] := S;
  BO.Invalidate;
  BO.Rebuild;
  BO.Validate;
  PCBServer.SendMessageToRobots(BO.I_ObjectAddress, c_Broadcast, PCBM_EndModify, c_NoEventData);
End;

Procedure SetupRules;
Var
  Iter : IPCB_BoardIterator;
  R : IPCB_Rule;
  L : TLayer;
  NewR : IPCB_Rule;
Begin
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eRuleObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  R := Iter.FirstPCBObject;
  While R <> Nil Do
  Begin
    If R.RuleKind = eRule_Clearance Then R.Gap := MM(0.2);
    If R.RuleKind = eRule_MaxMinWidth Then
    Begin
      R.MinWidth[eTopLayer] := MM(0.2);    R.MinWidth[eBottomLayer] := MM(0.2);
      R.MaxWidth[eTopLayer] := MM(1.0);    R.MaxWidth[eBottomLayer] := MM(1.0);
      R.FavoredWidth[eTopLayer] := MM(0.25); R.FavoredWidth[eBottomLayer] := MM(0.25);
    End;
    If R.RuleKind = eRule_RoutingViaStyle Then
    Begin
      R.MinWidth := MM(0.6); R.MaxWidth := MM(0.8); R.PreferedWidth := MM(0.6);
      R.MinHoleWidth := MM(0.3); R.MaxHoleWidth := MM(0.4); R.PreferedHoleWidth := MM(0.3);
    End;
    R := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  NewR := PCBServer.PCBRuleFactory(eRule_MaxMinWidth);
  NewR.Name := 'Power_Width';
  NewR.Scope1Expression := 'InNet(''GND'') Or InNet(''VIN'') Or InNet(''VCCUSB'') Or InNet(''VDD3V3'') Or InNet(''VCC3V3'')';
  NewR.MinWidth[eTopLayer] := MM(0.2);    NewR.MinWidth[eBottomLayer] := MM(0.2);
  NewR.MaxWidth[eTopLayer] := MM(1.0);    NewR.MaxWidth[eBottomLayer] := MM(1.0);
  NewR.FavoredWidth[eTopLayer] := MM(0.5); NewR.FavoredWidth[eBottomLayer] := MM(0.5);
  Board.AddPCBObject(NewR);
End;


Procedure PlaceHeader(Des : String; X, Y : Double);
Var
  Comp : IPCB_Component;
  r : Integer;
  x1, y1, x15, y15 : TCoord;
Begin
  Comp := FindComp(Des);
  If Comp = Nil Then Exit;
  PCBServer.SendMessageToRobots(Comp.I_ObjectAddress, c_Broadcast, PCBM_BeginModify, c_NoEventData);
  If Comp.Layer <> eBottomLayer Then Comp.Layer := eBottomLayer;
  r := 0;
  While r < 360 Do
  Begin
    Comp.Rotation := r;
    PadBox(Comp, '1', x1, y1);
    PadBox(Comp, '15', x15, y15);
    If (y15 - y1) > MM(30) Then Break;
    r := r + 90;
  End;
  PadBox(Comp, '1', x1, y1);
  Comp.MoveByXY(OX + MM(X) - x1, OY + MM(Y) - y1);
  PCBServer.SendMessageToRobots(Comp.I_ObjectAddress, c_Broadcast, PCBM_EndModify, c_NoEventData);
End;

Procedure ESP32_Replace;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  If Board = Nil Then Exit;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  PCBServer.PreProcess;

  PlaceHeader('J1', 1.465, 9.86);
  PlaceHeader('J2', 26.865, 9.86);

  Place('U3', '', 14.165, 35.7, 0, False);

  { Row under module }
  Place('C4', '', 5.0, 24.2, 0, False);
  Place('R4', '', 5.0, 22.4, 0, False);
  Place('RED', '', 8.6, 23.3, 90, False);
  Place('R14', '', 10.6, 23.3, 90, False);
  Place('R5', '', 12.6, 23.3, 90, False);
  Place('R6', '', 14.6, 23.3, 90, False);
  Place('R15', '', 16.6, 23.3, 90, False);
  Place('BLUE', '', 18.6, 23.3, 90, False);
  Place('R10', '', 23.3, 24.2, 0, False);
  Place('R11', '', 23.3, 22.4, 0, False);

  { Regulator (left), auto-reset (middle), USB-UART (right) }
  Place('U1', '', 6.8, 17.8, 90, False);
  Place('R12', '', 12.4, 16.2, 0, False);
  Place('R13', '', 15.9, 16.2, 0, False);
  Place('VT1', '', 12.4, 19.3, 0, False);
  Place('VT2', '', 15.9, 19.3, 0, False);
  Place('U2', '', 20.8, 17.8, 0, False);

  { Middle block above USB }
  Place('C1', '', 10.3, 13.3, 0, False);
  Place('C3', '', 14.165, 13.3, 0, False);
  Place('R1', '', 18.0, 13.3, 0, False);
  Place('D1', '', 10.9, 10.6, 0, False);
  Place('C2', '', 14.9, 10.6, 0, False);
  Place('R2', '', 18.0, 10.6, 0, False);
  Place('R3', '', 18.0, 7.9, 0, False);

  { Bottom: buttons (rotated to fit), USB centered at the edge }
  Place('EN', '', 5.8, 9.0, 90, False);
  Place('BOOT', '', 22.53, 9.0, 90, False);
  Place('USB', '', 14.165, 3.0, 0, False);

  SetupRules;

  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Da dat lai xong linh kien.');
End;

Procedure ESP32_Place;
Var
  W, H : Double;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  If Board = Nil Then
  Begin
    ShowMessage('Hay mo file PCB1.PcbDoc truoc khi chay script');
    Exit;
  End;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  W := 28.33; H := 51.45;

  PCBServer.PreProcess;

  { Board shape + outline on Mechanical 1 }
  SetBoardShape(W, H);
  AddLine(0, 0, W, 0); AddLine(W, 0, W, H); AddLine(W, H, 0, H); AddLine(0, H, 0, 0);

  { 4 mounting holes: 23.37 mm between centers horizontally }
  AddHole('H1', 2.48, 2.48);
  AddHole('H2', 25.85, 2.48);
  AddHole('H3', 2.48, 48.97);
  AddHole('H4', 25.85, 48.97);

  { Headers on bottom layer, 25.40 mm apart, pin 1 (VIN / 3V3) at the bottom }
  Place('J1', '1', 1.465, 9.86, 0, True);
  Place('J2', '1', 26.865, 9.86, 0, True);

  { ESP32 module }
  Place('U3', '', 14.165, 35.7, 0, False);

  { Row 1 (under the module) }
  Place('C4', '', 6.6, 22.7, 0, False);
  Place('R4', '', 6.6, 20.7, 0, False);
  Place('RED', '', 9.3, 21.7, 90, False);
  Place('R14', '', 10.9, 21.7, 90, False);
  Place('R1', '', 12.5, 21.7, 90, False);
  Place('R5', '', 14.1, 21.7, 90, False);
  Place('R6', '', 15.7, 21.7, 90, False);
  Place('R15', '', 17.3, 21.7, 90, False);
  Place('BLUE', '', 18.9, 21.7, 90, False);
  Place('R10', '', 21.9, 22.7, 0, False);
  Place('R11', '', 21.9, 20.7, 0, False);

  { Row 2 }
  Place('C3', '', 7.4, 17.6, 0, False);
  Place('R12', '', 11.4, 17.6, 90, False);
  Place('VT1', '', 14.1, 17.6, 0, False);
  Place('VT2', '', 19.8, 17.6, 0, False);
  Place('R13', '', 22.6, 17.6, 90, False);

  { Regulator + USB-UART }
  Place('U1', '', 9.2, 12.3, 90, False);
  Place('U2', '', 19.8, 12.3, 0, False);

  { Row 3 }
  Place('C1', '', 6.4, 7.7, 0, False);
  Place('D1', '', 10.3, 7.7, 0, False);
  Place('C2', '', 14.0, 7.7, 0, False);
  Place('R2', '', 18.2, 7.7, 0, False);
  Place('R3', '', 22.0, 7.7, 0, False);

  { Bottom edge: buttons + USB }
  Place('EN', '', 5.9, 3.1, 0, False);
  Place('BOOT', '', 22.4, 3.1, 0, False);
  Place('USB', '', 14.165, 2.4, 0, False);

  SetupRules;

  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  Client.SendMessage('PCB:Zoom', 'Action=Board', 255, Client.CurrentView);
  ShowMessage('Da dat xong linh kien.');
End;

Procedure ESP32_PostFix;
Begin
  PCBServer.PostProcess;
  ShowMessage('PostProcess done');
End;

Procedure ESP32_MoveU3;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  PCBServer.PreProcess;
  Place('U3', '', 14.165, 35.7, 0, False);
  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
End;

Procedure AddKO(x1, y1, x2, y2 : Double);
Var T : IPCB_Track;
Begin
  T := PCBServer.PCBObjectFactory(eTrackObject, eNoDimension, eCreate_Default);
  T.x1 := OX + MM(x1); T.y1 := OY + MM(y1);
  T.x2 := OX + MM(x2); T.y2 := OY + MM(y2);
  T.Layer := eKeepOutLayer;
  T.Width := MM(0.2);
  Board.AddPCBObject(T);
  PCBServer.SendMessageToRobots(Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, T.I_ObjectAddress);
End;

Procedure ESP32_Keepout;
Var W, H : Double;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  W := 28.33; H := 51.45;
  PCBServer.PreProcess;
  AddKO(0, 0, W, 0); AddKO(W, 0, W, H); AddKO(W, H, 0, H); AddKO(0, H, 0, 0);
  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
End;

Procedure ESP32_Adjust;
Var
  Iter : IPCB_BoardIterator;
  T : IPCB_Track;
  W, H : Double;
  Del : TList;
  i : Integer;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  W := 28.33; H := 51.45;
  PCBServer.PreProcess;

  { split top keep-out line so it does not touch the antenna keep-out of U3 }
  Del := TList.Create;
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject));
  Iter.AddFilter_LayerSet(MkSet(eKeepOutLayer));
  Iter.AddFilter_Method(eProcessAll);
  T := Iter.FirstPCBObject;
  While T <> Nil Do
  Begin
    If (T.y1 = OY + MM(H)) And (T.y2 = OY + MM(H)) Then Del.Add(T);
    T := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);
  For i := 0 To Del.Count - 1 Do Board.RemovePCBObject(Del.Items[i]);
  Del.Free;
  AddKO(0, H, 4.8, H);
  AddKO(23.5, H, W, H);

  { free the right-side channel between U3 and J2 }
  Place('RED', '', 8.4, 23.3, 90, False);
  Place('R14', '', 10.2, 23.3, 90, False);
  Place('R5', '', 12.0, 23.3, 90, False);
  Place('R6', '', 13.8, 23.3, 90, False);
  Place('R15', '', 15.6, 23.3, 90, False);
  Place('BLUE', '', 17.4, 23.3, 90, False);
  Place('R10', '', 19.2, 23.3, 90, False);
  Place('R11', '', 21.0, 23.3, 90, False);

  { more room between U1 and VT1 }
  Place('U1', '', 6.3, 17.8, 90, False);

  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Adjust done');
End;

Procedure ESP32_Adjust2;
Var
  Iter : IPCB_BoardIterator;
  T : IPCB_Track;
  F : IPCB_Fill;
  R : IPCB_Rule;
  H : Double;
  Del : TList;
  i : Integer;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  H := 51.45;
  PCBServer.PreProcess;

  { remove the full-width top keep-out track }
  Del := TList.Create;
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject));
  Iter.AddFilter_LayerSet(MkSet(eKeepOutLayer));
  Iter.AddFilter_Method(eProcessAll);
  T := Iter.FirstPCBObject;
  While T <> Nil Do
  Begin
    If (Abs(T.y1 - (OY + MM(H))) < MM(0.05)) And (Abs(T.y2 - (OY + MM(H))) < MM(0.05)) And (Abs(T.x2 - T.x1) > MM(20)) Then Del.Add(T);
    T := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);
  For i := 0 To Del.Count - 1 Do Board.RemovePCBObject(Del.Items[i]);
  Del.Free;

  { bottom-layer keep-out under U2 thermal vias }
  F := PCBServer.PCBObjectFactory(eFillObject, eNoDimension, eCreate_Default);
  F.X1Location := OX + MM(19.1);
  F.Y1Location := OY + MM(16.1);
  F.X2Location := OX + MM(22.5);
  F.Y2Location := OY + MM(19.5);
  F.Rotation := 0;
  F.Layer := eBottomLayer;
  F.IsKeepout := True;
  Board.AddPCBObject(F);
  PCBServer.SendMessageToRobots(Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, F.I_ObjectAddress);

  { placement tweaks }
  Place('U1', '', 6.6, 17.8, 90, False);
  Place('VT1', '', 12.7, 19.3, 0, False);
  Place('R12', '', 12.7, 16.2, 0, False);

  { signal width 0.2 mm preferred }
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eRuleObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  R := Iter.FirstPCBObject;
  While R <> Nil Do
  Begin
    If (R.RuleKind = eRule_MaxMinWidth) And (R.Name = 'Width') Then
    Begin
      R.FavoredWidth[eTopLayer] := MM(0.2); R.FavoredWidth[eBottomLayer] := MM(0.2);
    End;
    R := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Adjust2 done');
End;

Procedure ESP32_Adjust3;
Var
  Iter : IPCB_BoardIterator;
  F : IPCB_Fill;
  NF : IPCB_Fill;
  N : IPCB_Net;
  Del : TList;
  i : Integer;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  PCBServer.PreProcess;

  Del := TList.Create;
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eFillObject));
  Iter.AddFilter_LayerSet(MkSet(eBottomLayer));
  Iter.AddFilter_Method(eProcessAll);
  F := Iter.FirstPCBObject;
  While F <> Nil Do
  Begin
    If F.IsKeepout Then Del.Add(F);
    F := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);
  For i := 0 To Del.Count - 1 Do Board.RemovePCBObject(Del.Items[i]);
  Del.Free;

  N := Nil;
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eNetObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  N := Iter.FirstPCBObject;
  While N <> Nil Do
  Begin
    If N.Name = 'GND' Then Break;
    N := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  NF := PCBServer.PCBObjectFactory(eFillObject, eNoDimension, eCreate_Default);
  NF.X1Location := OX + MM(19.2);
  NF.Y1Location := OY + MM(16.2);
  NF.X2Location := OX + MM(22.4);
  NF.Y2Location := OY + MM(19.4);
  NF.Rotation := 0;
  NF.Layer := eBottomLayer;
  If N <> Nil Then NF.Net := N;
  Board.AddPCBObject(NF);
  PCBServer.SendMessageToRobots(Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, NF.I_ObjectAddress);

  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Adjust3 done');
End;

Function NetInList(L : TStringList; S : String) : Boolean;
Begin
  Result := L.IndexOf(S) >= 0;
End;

Procedure ESP32_Fix1;
Var
  Iter : IPCB_BoardIterator;
  P : IPCB_Primitive;
  Nets : TStringList;
  Del : TList;
  i : Integer;
  nm : String;
  Msg : String;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  Nets := TStringList.Create;
  Del := TList.Create;
  Nets.Add('GPIO0');

  { find nets of tracks outside the J2 column (x > 27.6 mm) and of the close via pair }
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject, eViaObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If (Not P.InComponent) And (P.Net <> Nil) Then
    Begin
      nm := P.Net.Name;
      If P.ObjectId = eTrackObject Then
      Begin
        If ((P.x1 > OX + MM(27.6)) Or (P.x2 > OX + MM(27.6))) And (P.Layer <> eKeepOutLayer) Then
          If (nm <> 'GND') And (Not NetInList(Nets, nm)) Then Nets.Add(nm);
      End
      Else
      Begin
        If (Abs(P.x - (OX + MM(20.066))) < MM(0.05)) And (P.y > OY + MM(22.0)) And (P.y < OY + MM(22.7)) Then
          If (nm <> 'GND') And (Not NetInList(Nets, nm)) Then Nets.Add(nm);
        { duplicate free via on top of the U2 thermal via }
        If (Abs(P.x - (OX + MM(20.8))) < MM(0.02)) And (Abs(P.y - (OY + MM(17.8))) < MM(0.02)) Then Del.Add(P);
      End;
    End;
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  { remove every free track/via of the collected nets }
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject, eViaObject, eArcObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If (Not P.InComponent) And (P.Net <> Nil) Then
      If NetInList(Nets, P.Net.Name) Then
        If Del.IndexOf(P) < 0 Then Del.Add(P);
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  PCBServer.PreProcess;
  For i := 0 To Del.Count - 1 Do Board.RemovePCBObject(Del.Items[i]);
  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;

  Msg := 'Removed ' + IntToStr(Del.Count) + ' objects. Nets: ' + Nets.CommaText;
  Del.Free;
  Nets.Free;
  ShowMessage(Msg);
End;

Procedure ESP32_Fix2;
Var
  Iter : IPCB_BoardIterator;
  P : IPCB_Primitive;
  V : IPCB_Via;
  Del : TList;
  i, nNoNet, nVia : Integer;
  vx, vy : Double;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  Del := TList.Create;
  nNoNet := 0; nVia := 0;

  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject));
  Iter.AddFilter_LayerSet(MkSet(eTopLayer, eBottomLayer));
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If (Not P.InComponent) And ((P.Net = Nil) Or (P.x1 > OX + MM(27.5)) Or (P.x2 > OX + MM(27.5))) Then
    Begin
      Del.Add(P); Inc(nNoNet);
    End;
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  { free vias stacked on the U2 thermal vias (19.7/20.8/21.9 x 16.7/17.8/18.9) }
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eViaObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  V := Iter.FirstPCBObject;
  While V <> Nil Do
  Begin
    If Not V.InComponent Then
    Begin
      vx := CoordToMMs(V.x - OX);
      vy := CoordToMMs(V.y - OY);
      If (vx > 19.5) And (vx < 22.1) And (vy > 16.5) And (vy < 19.1) Then
      Begin
        Del.Add(V); Inc(nVia);
      End;
    End;
    V := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  PCBServer.PreProcess;
  For i := 0 To Del.Count - 1 Do Board.RemovePCBObject(Del.Items[i]);
  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  Del.Free;
  ShowMessage('No-net tracks removed: ' + IntToStr(nNoNet) + ', vias removed: ' + IntToStr(nVia));
End;

Procedure ESP32_Fix3;
Var
  Iter : IPCB_BoardIterator;
  P : IPCB_Primitive;
  Del : TInterfaceList;
  Nets : TStringList;
  i : Integer;
  vx, vy : Double;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  Nets := TStringList.Create;
  Nets.Add('TX0'); Nets.Add('GPIO5'); Nets.Add('GPIO0');
  Del := TInterfaceList.Create;

  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject, eViaObject, eArcObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If Not P.InComponent Then
    Begin
      If (P.Net <> Nil) And (P.Layer <> eKeepOutLayer) Then
      Begin
        If Nets.IndexOf(P.Net.Name) >= 0 Then Del.Add(P);
      End;
      If P.ObjectId = eViaObject Then
      Begin
        vx := CoordToMMs(P.x - OX);
        vy := CoordToMMs(P.y - OY);
        If (vx > 19.5) And (vx < 22.1) And (vy > 16.5) And (vy < 19.1) Then
          If Del.IndexOf(P) < 0 Then Del.Add(P);
      End;
    End;
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  PCBServer.PreProcess;
  For i := 0 To Del.Count - 1 Do
  Begin
    P := Del.Items[i];
    Board.RemovePCBObject(P);
  End;
  AddKO(28.05, 8.0, 28.05, 46.5);
  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Fix3 removed ' + IntToStr(Del.Count) + ' objects');
  Nets.Free;
End;

Procedure ESP32_Adjust4;
Var
  Iter : IPCB_BoardIterator;
  P : IPCB_Primitive;
  Del : TInterfaceList;
  NF : IPCB_Fill;
  N : IPCB_Net;
  i : Integer;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  Del := TInterfaceList.Create;

  { remove all free routing + old fills on bottom }
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject, eViaObject, eArcObject, eFillObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If (Not P.InComponent) And (P.Net <> Nil) Then Del.Add(P)
    Else If (Not P.InComponent) And (P.ObjectId = eFillObject) Then Del.Add(P);
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  N := Nil;
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eNetObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  N := Iter.FirstPCBObject;
  While N <> Nil Do
  Begin
    If N.Name = 'GND' Then Break;
    N := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  PCBServer.PreProcess;
  For i := 0 To Del.Count - 1 Do
  Begin
    P := Del.Items[i];
    Board.RemovePCBObject(P);
  End;

  { new arrangement of the lower-middle area }
  Place('U2', '', 14.165, 11.0, 0, False);
  Place('D1', '', 9.9, 9.0, 90, False);
  Place('C1', '', 9.9, 12.6, 90, False);
  Place('R1', '', 18.4, 8.8, 90, False);
  Place('R2', '', 18.4, 11.1, 90, False);
  Place('R3', '', 18.4, 13.4, 90, False);
  Place('C3', '', 20.2, 16.4, 0, False);
  Place('C2', '', 20.2, 18.4, 0, False);

  { GND copper under the U2 thermal vias (bottom) }
  NF := PCBServer.PCBObjectFactory(eFillObject, eNoDimension, eCreate_Default);
  NF.X1Location := OX + MM(14.165 - 1.6);
  NF.Y1Location := OY + MM(11.0 - 1.6);
  NF.X2Location := OX + MM(14.165 + 1.6);
  NF.Y2Location := OY + MM(11.0 + 1.6);
  NF.Rotation := 0;
  NF.Layer := eBottomLayer;
  If N <> Nil Then NF.Net := N;
  Board.AddPCBObject(NF);
  PCBServer.SendMessageToRobots(Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, NF.I_ObjectAddress);

  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Adjust4 done, removed ' + IntToStr(Del.Count));
End;

Procedure ESP32_Adjust5;
Var
  Iter : IPCB_BoardIterator;
  P : IPCB_Primitive;
  Del : TInterfaceList;
  NF : IPCB_Fill;
  N : IPCB_Net;
  i : Integer;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  Del := TInterfaceList.Create;

  { remove all free routing + old fills on bottom }
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject, eViaObject, eArcObject, eFillObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If (Not P.InComponent) And (P.Net <> Nil) Then Del.Add(P)
    Else If (Not P.InComponent) And (P.ObjectId = eFillObject) Then Del.Add(P);
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  N := Nil;
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eNetObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  N := Iter.FirstPCBObject;
  While N <> Nil Do
  Begin
    If N.Name = 'GND' Then Break;
    N := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  PCBServer.PreProcess;
  For i := 0 To Del.Count - 1 Do
  Begin
    P := Del.Items[i];
    Board.RemovePCBObject(P);
  End;

  { new arrangement of the lower-middle area }
  Place('U2', '', 14.165, 11.0, 0, False);
  Place('D1', '', 9.9, 9.0, 90, False);
  Place('C1', '', 9.9, 13.3, 90, False);
  Place('R1', '', 18.4, 8.1, 90, False);
  Place('R2', '', 18.4, 10.85, 90, False);
  Place('R3', '', 18.4, 13.6, 90, False);
  Place('C3', '', 20.2, 16.4, 0, False);
  Place('C2', '', 20.2, 18.4, 0, False);

  { GND copper under the U2 thermal vias (bottom) }
  NF := PCBServer.PCBObjectFactory(eFillObject, eNoDimension, eCreate_Default);
  NF.X1Location := OX + MM(14.165 - 1.6);
  NF.Y1Location := OY + MM(11.0 - 1.6);
  NF.X2Location := OX + MM(14.165 + 1.6);
  NF.Y2Location := OY + MM(11.0 + 1.6);
  NF.Rotation := 0;
  NF.Layer := eBottomLayer;
  If N <> Nil Then NF.Net := N;
  Board.AddPCBObject(NF);
  PCBServer.SendMessageToRobots(Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, NF.I_ObjectAddress);

  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Adjust5 done, removed ' + IntToStr(Del.Count));
End;

Procedure ESP32_Fix4;
Var
  Iter : IPCB_BoardIterator;
  P : IPCB_Primitive;
  Del : TInterfaceList;
  Nets : TStringList;
  i, nV : Integer;
  vx, vy : Double;
  Comp : IPCB_Component;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  Nets := TStringList.Create;
  Nets.Sorted := True;
  Nets.Duplicates := dupIgnore;
  Del := TInterfaceList.Create;
  nV := 0;

  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject, eViaObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If Not P.InComponent Then
    Begin
      If (P.ObjectId = eTrackObject) And (P.Layer = eBottomLayer) And (P.Net <> Nil) Then
      Begin
        If ((CoordToMMs(P.x1 - OX) > 25.6) And (CoordToMMs(P.x1 - OX) < 26.0)) Or
           ((CoordToMMs(P.x2 - OX) > 25.6) And (CoordToMMs(P.x2 - OX) < 26.0)) Then
          If (CoordToMMs(P.y1 - OY) > 20) And (CoordToMMs(P.y1 - OY) < 40) Then
            Nets.Add(P.Net.Name);
      End;
      If P.ObjectId = eViaObject Then
      Begin
        vx := CoordToMMs(P.x - OX);
        vy := CoordToMMs(P.y - OY);
        If (vx > 12.9) And (vx < 15.5) And (vy > 9.7) And (vy < 12.3) Then
        Begin
          Del.Add(P); Inc(nV);
        End;
      End;
    End;
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  PCBServer.PreProcess;
  For i := 0 To Del.Count - 1 Do
  Begin
    P := Del.Items[i];
    Board.RemovePCBObject(P);
  End;
  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Removed dup vias: ' + IntToStr(nV) + '  Nets in right channel: ' + Nets.CommaText);
  Nets.Free;
End;

Procedure ESP32_Fix5;
Var
  Iter : IPCB_BoardIterator;
  P : IPCB_Primitive;
  Del : TInterfaceList;
  Nets : TStringList;
  i : Integer;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  Nets := TStringList.Create;
  Nets.Add('GPIO4'); Nets.Add('RX0'); Nets.Add('TX0');
  Nets.Add('NetR1_2'); Nets.Add('NetR2_1'); Nets.Add('NetR3_1');
  Del := TInterfaceList.Create;

  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject, eViaObject, eArcObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If (Not P.InComponent) And (P.Net <> Nil) Then
      If Nets.IndexOf(P.Net.Name) >= 0 Then Del.Add(P);
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  PCBServer.PreProcess;
  For i := 0 To Del.Count - 1 Do
  Begin
    P := Del.Items[i];
    Board.RemovePCBObject(P);
  End;
  Place('R1', '', 18.4, 8.1, 90, False);
  Place('R2', '', 18.4, 10.85, 90, False);
  Place('R3', '', 18.4, 13.6, 90, False);
  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Fix5 removed ' + IntToStr(Del.Count));
  Nets.Free;
End;

Function NetName(P : IPCB_Primitive) : String;
Begin
  If P.Net = Nil Then Result := '-' Else Result := P.Net.Name;
End;

Function F2S(c : TCoord) : String;
Begin
  Result := FloatToStrF(CoordToMMs(c), ffFixed, 10, 4);
End;

Procedure ESP32_Export;
Var
  Iter : IPCB_BoardIterator;
  P : IPCB_Primitive;
  SL : TStringList;
  R : TCoordRect;
  s, cn : String;
  Fn : String;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  SL := TStringList.Create;

  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(ePadObject, eTrackObject, eArcObject, eViaObject, eFillObject, eRegionObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If P.InComponent Then cn := P.Component.Name.Text Else cn := '-';
    If P.ObjectId = ePadObject Then
      s := 'P|' + cn + '|' + P.Name + '|' + NetName(P) + '|' + Layer2String(P.Layer) + '|' + F2S(P.x - OX) + '|' + F2S(P.y - OY) + '|' +
           F2S(P.TopXSize) + '|' + F2S(P.TopYSize) + '|' + FloatToStr(P.Rotation) + '|' + IntToStr(P.TopShape) + '|' + F2S(P.HoleSize)
    Else If P.ObjectId = eTrackObject Then
      s := 'T|' + cn + '|' + NetName(P) + '|' + Layer2String(P.Layer) + '|' + F2S(P.x1 - OX) + '|' + F2S(P.y1 - OY) + '|' + F2S(P.x2 - OX) + '|' + F2S(P.y2 - OY) + '|' + F2S(P.Width)
    Else If P.ObjectId = eArcObject Then
      s := 'A|' + cn + '|' + NetName(P) + '|' + Layer2String(P.Layer) + '|' + F2S(P.XCenter - OX) + '|' + F2S(P.YCenter - OY) + '|' + F2S(P.Radius) + '|' + FloatToStr(P.StartAngle) + '|' + FloatToStr(P.EndAngle) + '|' + F2S(P.LineWidth)
    Else If P.ObjectId = eViaObject Then
      s := 'V|' + cn + '|' + NetName(P) + '|' + F2S(P.x - OX) + '|' + F2S(P.y - OY) + '|' + F2S(P.Size) + '|' + F2S(P.HoleSize)
    Else
    Begin
      R := P.BoundingRectangle;
      If P.ObjectId = eFillObject Then s := 'F|' Else s := 'R|';
      s := s + cn + '|' + NetName(P) + '|' + Layer2String(P.Layer) + '|' + F2S(R.Left - OX) + '|' + F2S(R.Bottom - OY) + '|' + F2S(R.Right - OX) + '|' + F2S(R.Top - OY);
      If P.ObjectId = eRegionObject Then
      Begin
        If P.IsKeepout Then s := s + '|KO' Else s := s + '|CU';
      End;
    End;
    SL.Add(s);
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);
  Fn := ExtractFilePath(Board.FileName) + 'Scripts\geometry.txt';
  SL.SaveToFile(Fn);
  ShowMessage('Exported ' + IntToStr(SL.Count) + ' objects to ' + Fn);
  SL.Free;
End;

Function NetByName(Nm : String) : IPCB_Net;
Var
  Iter : IPCB_BoardIterator;
  N : IPCB_Net;
Begin
  Result := Nil;
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eNetObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  N := Iter.FirstPCBObject;
  While N <> Nil Do
  Begin
    If N.Name = Nm Then
    Begin
      Result := N;
      Break;
    End;
    N := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);
End;

Procedure ESP32_DelNets;
Var
  Iter : IPCB_BoardIterator;
  P : IPCB_Primitive;
  Del : TInterfaceList;
  Nets : TStringList;
  i : Integer;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  Nets := TStringList.Create;
  Nets.LoadFromFile(ExtractFilePath(Board.FileName) + 'Scripts\delnets.txt');
  Del := TInterfaceList.Create;
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject, eViaObject, eArcObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If (Not P.InComponent) And (P.Net <> Nil) Then
      If Nets.IndexOf(P.Net.Name) >= 0 Then Del.Add(P);
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);
  PCBServer.PreProcess;
  For i := 0 To Del.Count - 1 Do
  Begin
    P := Del.Items[i];
    Board.RemovePCBObject(P);
  End;
  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('DelNets removed ' + IntToStr(Del.Count) + ' for ' + Nets.CommaText);
  Nets.Free;
End;

Procedure ESP32_Import;
Var
  SL, F : TStringList;
  i : Integer;
  T : IPCB_Track;
  V : IPCB_Via;
  N : IPCB_Net;
  nT, nV : Integer;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  SL := TStringList.Create;
  SL.LoadFromFile(ExtractFilePath(Board.FileName) + 'Scripts\routes.txt');
  F := TStringList.Create;
  F.Delimiter := ' ';
  F.StrictDelimiter := True;
  nT := 0; nV := 0;
  PCBServer.PreProcess;
  For i := 0 To SL.Count - 1 Do
  Begin
    F.DelimitedText := SL[i];
    If F.Count >= 2 Then N := NetByName(F[1]);
    If F.Count < 2 Then
    Begin
    End
    Else If F[0] = 'T' Then
    Begin
      T := PCBServer.PCBObjectFactory(eTrackObject, eNoDimension, eCreate_Default);
      If F[2] = 'B' Then T.Layer := eBottomLayer Else T.Layer := eTopLayer;
      T.x1 := OX + MMsToCoord(StrToFloat(F[3]));
      T.y1 := OY + MMsToCoord(StrToFloat(F[4]));
      T.x2 := OX + MMsToCoord(StrToFloat(F[5]));
      T.y2 := OY + MMsToCoord(StrToFloat(F[6]));
      T.Width := MMsToCoord(StrToFloat(F[7]));
      If N <> Nil Then T.Net := N;
      Board.AddPCBObject(T);
      PCBServer.SendMessageToRobots(Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, T.I_ObjectAddress);
      Inc(nT);
    End
    Else If F[0] = 'V' Then
    Begin
      V := PCBServer.PCBObjectFactory(eViaObject, eNoDimension, eCreate_Default);
      V.x := OX + MMsToCoord(StrToFloat(F[2]));
      V.y := OY + MMsToCoord(StrToFloat(F[3]));
      V.Size := MMsToCoord(StrToFloat(F[4]));
      V.HoleSize := MMsToCoord(StrToFloat(F[5]));
      V.LowLayer := eBottomLayer;
      V.HighLayer := eTopLayer;
      If N <> Nil Then V.Net := N;
      Board.AddPCBObject(V);
      PCBServer.SendMessageToRobots(Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, V.I_ObjectAddress);
      Inc(nV);
    End;
  End;
  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Imported tracks: ' + IntToStr(nT) + ', vias: ' + IntToStr(nV));
  F.Free;
  SL.Free;
End;

Procedure AddLabel(S : String; XR, YC : Double);
Var
  T : IPCB_Text;
  L : Double;
Begin
  { rotated 90: string runs +Y from anchor, glyph height extends to -X }
  L := Length(S) * 0.8 * 0.8;
  T := PCBServer.PCBObjectFactory(eTextObject, eNoDimension, eCreate_Default);
  T.UseTTFonts := False;
  T.Layer := eTopOverlay;
  T.Text := S;
  T.Size := MM(0.8);
  T.Width := MM(0.13);
  T.Rotation := 90;
  T.XLocation := OX + MM(XR);
  T.YLocation := OY + MM(YC - L / 2);
  Board.AddPCBObject(T);
  PCBServer.SendMessageToRobots(Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, T.I_ObjectAddress);
End;

Procedure ESP32_Widen;
Var
  Iter : IPCB_BoardIterator;
  P : IPCB_Primitive;
  Mov, Del : TInterfaceList;
  C : IPCB_Component;
  i : Integer;
  W, H, DX, X1L, X2R : Double;
  LN, RN : TStringList;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  DX := 1.27;
  W := 28.33 + 2 * DX;
  H := 51.45;
  Mov := TInterfaceList.Create;
  Del := TInterfaceList.Create;

  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTrackObject, eViaObject, eArcObject, eFillObject, ePadObject, eTextObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If Not P.InComponent Then
    Begin
      If (P.ObjectId = eTrackObject) And ((P.Layer = eKeepOutLayer) Or (P.Layer = eMechanical1)) Then Del.Add(P)
      Else If P.ObjectId = ePadObject Then Del.Add(P)   { mounting holes, re-created }
      Else If (P.Layer = eTopLayer) Or (P.Layer = eBottomLayer) Or (P.ObjectId = eViaObject) Then Mov.Add(P);
    End;
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  PCBServer.PreProcess;
  For i := 0 To Del.Count - 1 Do
  Begin
    P := Del.Items[i];
    Board.RemovePCBObject(P);
  End;
  For i := 0 To Mov.Count - 1 Do
  Begin
    P := Mov.Items[i];
    PCBServer.SendMessageToRobots(P.I_ObjectAddress, c_Broadcast, PCBM_BeginModify, c_NoEventData);
    P.MoveByXY(MM(DX), 0);
    PCBServer.SendMessageToRobots(P.I_ObjectAddress, c_Broadcast, PCBM_EndModify, c_NoEventData);
  End;

  { move every component except the headers }
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eComponentObject));
  Iter.AddFilter_LayerSet(AllLayers);
  Iter.AddFilter_Method(eProcessAll);
  C := Iter.FirstPCBObject;
  While C <> Nil Do
  Begin
    If (C.Name.Text <> 'J1') And (C.Name.Text <> 'J2') Then
    Begin
      PCBServer.SendMessageToRobots(C.I_ObjectAddress, c_Broadcast, PCBM_BeginModify, c_NoEventData);
      C.MoveByXY(MM(DX), 0);
      PCBServer.SendMessageToRobots(C.I_ObjectAddress, c_Broadcast, PCBM_EndModify, c_NoEventData);
    End;
    C := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);

  { headers: 27.94 mm apart }
  PlaceHeader('J1', 1.465, 9.86);
  PlaceHeader('J2', W - 1.465, 9.86);

  { outline, keep-out, holes }
  SetBoardShape(W, H);
  AddLine(0, 0, W, 0); AddLine(W, 0, W, H); AddLine(W, H, 0, H); AddLine(0, H, 0, 0);
  AddKO(0, 0, W, 0); AddKO(W, 0, W, H); AddKO(0, H, 0, 0);
  AddKO(0, H, 4.8 + DX, H); AddKO(23.5 + DX, H, W, H);
  AddKO(W - 0.28, 8.0, W - 0.28, 46.5);
  AddHole('H1', 2.48, 2.48);
  AddHole('H2', W - 2.48, 2.48);
  AddHole('H3', 2.48, 48.97);
  AddHole('H4', W - 2.48, 48.97);

  { pin labels, pin 1 at bottom }
  LN := TStringList.Create;
  LN.CommaText := 'VIN,GND,D13,D12,D14,D27,D26,D25,D33,D32,D35,D34,VN,VP,EN';
  RN := TStringList.Create;
  RN.CommaText := '3V3,GND,D15,D2,D4,RX2,TX2,D5,D18,D19,D21,RX0,TX0,D22,D23';
  X1L := 1.465 + 0.8 + 0.25 + 0.8;
  X2R := W - 1.465 - 0.8 - 0.25;
  For i := 0 To 14 Do
  Begin
    AddLabel(LN[i], X1L, 9.86 + i * 2.54);
    AddLabel(RN[i], X2R, 9.86 + i * 2.54);
  End;
  LN.Free; RN.Free;

  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Widen done. Width = ' + FloatToStr(W) + ' mm, moved ' + IntToStr(Mov.Count) + ' free objects');
End;

Procedure ESP32_Relabel;
Var
  Iter : IPCB_BoardIterator;
  P : IPCB_Text;
  Del : TInterfaceList;
  LN, RN : TStringList;
  i : Integer;
  W, SZ, L, X1L, X2R, Y : Double;
  T : IPCB_Text;
Begin
  Board := PCBServer.GetCurrentPCBBoard;
  OX := Board.XOrigin;
  OY := Board.YOrigin;
  W := 30.87;
  SZ := 0.65;
  LN := TStringList.Create;
  LN.CommaText := 'VIN,GND,D13,D12,D14,D27,D26,D25,D33,D32,D35,D34,VN,VP,EN';
  RN := TStringList.Create;
  RN.CommaText := '3V3,GND,D15,D2,D4,RX2,TX2,D5,D18,D19,D21,RX0,TX0,D22,D23';
  Del := TInterfaceList.Create;
  Iter := Board.BoardIterator_Create;
  Iter.AddFilter_ObjectSet(MkSet(eTextObject));
  Iter.AddFilter_LayerSet(MkSet(eTopOverlay));
  Iter.AddFilter_Method(eProcessAll);
  P := Iter.FirstPCBObject;
  While P <> Nil Do
  Begin
    If (Not P.InComponent) And ((LN.IndexOf(P.Text) >= 0) Or (RN.IndexOf(P.Text) >= 0)) Then Del.Add(P);
    P := Iter.NextPCBObject;
  End;
  Board.BoardIterator_Destroy(Iter);
  PCBServer.PreProcess;
  For i := 0 To Del.Count - 1 Do
  Begin
    P := Del.Items[i];
    Board.RemovePCBObject(P);
  End;
  X1L := 1.465 + 0.8 + 0.36 + SZ;
  X2R := W - 1.465 - 0.8 - 0.36;
  For i := 0 To 29 Do
  Begin
    T := PCBServer.PCBObjectFactory(eTextObject, eNoDimension, eCreate_Default);
    T.UseTTFonts := False;
    T.Layer := eTopOverlay;
    If i < 15 Then T.Text := LN[i] Else T.Text := RN[i - 15];
    T.Size := MM(SZ);
    T.Width := MM(0.12);
    T.Rotation := 90;
    L := Length(T.Text) * SZ;
    Y := 9.86 + (i Mod 15) * 2.54 - L / 2;
    If i < 15 Then T.XLocation := OX + MM(X1L) Else T.XLocation := OX + MM(X2R);
    T.YLocation := OY + MM(Y);
    Board.AddPCBObject(T);
    PCBServer.SendMessageToRobots(Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, T.I_ObjectAddress);
  End;
  PCBServer.PostProcess;
  Board.ViewManager_FullUpdate;
  ShowMessage('Relabel: removed ' + IntToStr(Del.Count) + ', added 30');
  LN.Free; RN.Free;
End;
