// src/menu.mm — olliE GUI v2, полный файл.
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#include <cmath>

struct MenuState {
    bool  esp_enabled      = true;
    bool  esp_boxes        = true;
    bool  esp_corner_box   = false;
    bool  esp_names        = false;
    bool  esp_lines        = false;
    int   esp_line_anchor  = 0;
    bool  esp_hpbar        = true;
    bool  esp_distance     = false;
    bool  esp_skeleton     = false;
    bool  esp_vischeck     = false;
    bool  esp_draw_all     = false;
    float esp_max_dist     = 300.0f;
    float esp_box_width    = 1.0f;
    float esp_box_height   = 1.0f;
    float esp_line_width   = 1.5f;

    bool  aim_enabled      = false;
    float aim_fov          = 15.0f;
    float aim_smooth       = 4.0f;
    int   aim_hitbox       = 0;
    bool  aim_team_check   = true;
    bool  aim_visible_only = true;
    bool  aim_hold         = false;
    float aim_max_deg_tick = 30.0f;
    bool  aim_prediction   = false;
    float aim_pred_scale   = 0.5f;
    bool  aim_triggerbot   = false;
    float aim_trigger_delay= 50.0f;

    bool  menu_open        = true;
};
static MenuState g_state;

static UIColor* C_bg(void)     { return [UIColor colorWithRed:0.07 green:0.07 blue:0.09 alpha:0.94]; }
static UIColor* C_card(void)   { return [UIColor colorWithRed:0.12 green:0.12 blue:0.15 alpha:0.96]; }
static UIColor* C_accent(void) { return [UIColor colorWithRed:0.45 green:0.80 blue:1.00 alpha:1.0]; }
static UIColor* C_text(void)   { return [UIColor colorWithWhite:0.95 alpha:1.0]; }
static UIColor* C_dim(void)    { return [UIColor colorWithWhite:0.55 alpha:1.0]; }
static UIColor* C_track(void)  { return [UIColor colorWithWhite:0.20 alpha:1.0]; }

@interface OllieSwitch : UIControl
@property (nonatomic, assign, getter=isOn) BOOL on;
@end
@implementation OllieSwitch {
    UIView* _track; UIView* _knob;
}
- (instancetype)init {
    if (!(self = [super initWithFrame:CGRectMake(0, 0, 46, 26)])) return nil;
    self.backgroundColor = [UIColor clearColor];
    _track = [[UIView alloc] initWithFrame:self.bounds];
    _track.layer.cornerRadius = 13;
    _track.backgroundColor = C_track();
    _track.layer.borderWidth = 1.0;
    _track.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.06].CGColor;
    [self addSubview:_track];
    _knob = [[UIView alloc] initWithFrame:CGRectMake(3, 3, 20, 20)];
    _knob.layer.cornerRadius = 10;
    _knob.backgroundColor = [UIColor whiteColor];
    _knob.layer.shadowColor = [UIColor blackColor].CGColor;
    _knob.layer.shadowOpacity = 0.35;
    _knob.layer.shadowRadius = 3;
    _knob.layer.shadowOffset = CGSizeMake(0, 1);
    [self addSubview:_knob];
    [self addTarget:self action:@selector(tapped) forControlEvents:UIControlEventTouchUpInside];
    [self refresh:NO];
    return self;
}
- (void)tapped { self.on = !self.on; [self sendActionsForControlEvents:UIControlEventValueChanged]; }
- (void)setOn:(BOOL)on { if (_on == on) return; _on = on; [self refresh:YES]; }
- (void)refresh:(BOOL)animated {
    void (^apply)(void) = ^{
        _track.backgroundColor = self.on ? C_accent() : C_track();
        _knob.frame = self.on ? CGRectMake(23, 3, 20, 20) : CGRectMake(3, 3, 20, 20);
    };
    if (animated) [UIView animateWithDuration:0.16 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:apply completion:nil];
    else apply();
}
@end

@interface OllieSlider : UIControl
@property (nonatomic, assign) float value;
@property (nonatomic, assign) float minValue;
@property (nonatomic, assign) float maxValue;
@property (nonatomic, copy) NSString* title;
@property (nonatomic, copy) NSString* (^formatter)(float);
@end
@implementation OllieSlider {
    UILabel* _label; UILabel* _valueLabel;
    UIView* _track; UIView* _fill; UIView* _knob;
    CGFloat _thumb;
}
- (instancetype)initWithTitle:(NSString*)title min:(float)min max:(float)max value:(float)value {
    if (!(self = [super initWithFrame:CGRectZero])) return nil;
    _title = [title copy]; _minValue = min; _maxValue = max; _value = value; _thumb = 16.0;
    self.backgroundColor = [UIColor clearColor];
    _label = [UILabel new]; _label.text = _title;
    _label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    _label.textColor = C_text(); [self addSubview:_label];
    _valueLabel = [UILabel new];
    _valueLabel.font = [UIFont monospacedDigitSystemFontOfSize:13 weight:UIFontWeightSemibold];
    _valueLabel.textColor = C_accent(); _valueLabel.textAlignment = NSTextAlignmentRight;
    [self addSubview:_valueLabel];
    _track = [UIView new]; _track.layer.cornerRadius = 3; _track.backgroundColor = C_track();
    [self addSubview:_track];
    _fill = [UIView new]; _fill.layer.cornerRadius = 3; _fill.backgroundColor = C_accent();
    [_track addSubview:_fill];
    _knob = [UIView new]; _knob.backgroundColor = [UIColor whiteColor];
    _knob.layer.cornerRadius = _thumb/2;
    _knob.layer.shadowColor = [UIColor blackColor].CGColor;
    _knob.layer.shadowOpacity = 0.35; _knob.layer.shadowRadius = 3;
    _knob.layer.shadowOffset = CGSizeMake(0, 1);
    [self addSubview:_knob];
    [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pan:)]];
    [self refresh]; return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height;
    _label.frame = CGRectMake(0, 0, w*0.55, 18);
    _valueLabel.frame = CGRectMake(w*0.55, 0, w*0.45, 18);
    _track.frame = CGRectMake(0, h-10, w, 4);
    [self refreshFill];
}
- (void)refresh {
    float range = _maxValue - _minValue;
    float t = range > 0 ? (_value - _minValue) / range : 0;
    t = MAX(0.0f, MIN(1.0f, t));
    _valueLabel.text = _formatter ? _formatter(_value) : [NSString stringWithFormat:@"%.1f", _value];
    [self refreshFill];
}
- (void)refreshFill {
    CGFloat w = _track.bounds.size.width;
    float range = _maxValue - _minValue;
    float t = range > 0 ? (_value - _minValue) / range : 0;
    t = MAX(0.0f, MIN(1.0f, t));
    _fill.frame = CGRectMake(0, 0, w*t, _track.bounds.size.height);
    _knob.frame = CGRectMake(w*t - _thumb/2, _track.center.y - _thumb/2, _thumb, _thumb);
}
- (void)setValue:(float)value {
    float clamped = MAX(_minValue, MIN(_maxValue, value));
    if (fabsf(clamped - _value) < 1e-4f) return;
    _value = clamped; [self refresh];
}
- (void)pan:(UIPanGestureRecognizer*)g {
    CGFloat w = self.bounds.size.width;
    CGFloat x = [g locationInView:self].x;
    float t = MAX(0.0f, MIN(1.0f, x / w));
    self.value = _minValue + t * (_maxValue - _minValue);
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}
@end

@interface OllieSegment : UIControl
@property (nonatomic, assign) NSInteger selectedIndex;
@property (nonatomic, copy) NSArray<NSString*>* items;
@end
@implementation OllieSegment {
    NSMutableArray<UIView*>* _btns;
    NSMutableArray<UILabel*>* _lbls;
}
- (instancetype)initWithItems:(NSArray<NSString*>*)items selected:(NSInteger)sel {
    if (!(self = [super initWithFrame:CGRectZero])) return nil;
    _items = items; _selectedIndex = sel;
    _btns = [NSMutableArray new]; _lbls = [NSMutableArray new];
    self.backgroundColor = C_track(); self.layer.cornerRadius = 8;
    for (NSInteger i = 0; i < items.count; ++i) {
        UIView* b = [UIView new]; b.tag = i; b.layer.cornerRadius = 7;
        [b addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)]];
        [self addSubview:b]; [_btns addObject:b];
        UILabel* l = [UILabel new]; l.text = items[i];
        l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
        l.textAlignment = NSTextAlignmentCenter; l.textColor = C_dim();
        [b addSubview:l]; [_lbls addObject:l];
    }
    [self refresh]; return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width / _items.count;
    for (NSInteger i = 0; i < _btns.count; ++i) {
        _btns[i].frame = CGRectMake(i*w, 0, w, self.bounds.size.height);
        _lbls[i].frame = _btns[i].bounds;
    }
}
- (void)tap:(UITapGestureRecognizer*)g {
    self.selectedIndex = g.view.tag; [self refresh];
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}
- (void)setSelectedIndex:(NSInteger)s { _selectedIndex = s; [self refresh]; }
- (void)refresh {
    for (NSInteger i = 0; i < _btns.count; ++i) {
        BOOL active = (i == _selectedIndex);
        _btns[i].backgroundColor = active ? C_accent() : [UIColor clearColor];
        _lbls[i].textColor = active ? [UIColor blackColor] : C_dim();
    }
}
@end

@interface OllieRow : UIView
@property (nonatomic, strong) UILabel* label;
@property (nonatomic, strong) OllieSwitch* toggle;
- (instancetype)initWithTitle:(NSString*)title toggle:(BOOL)on target:(id)t action:(SEL)a;
@end
@implementation OllieRow
- (instancetype)initWithTitle:(NSString*)title toggle:(BOOL)on target:(id)t action:(SEL)a {
    if (!(self = [super initWithFrame:CGRectZero])) return nil;
    self.backgroundColor = C_card(); self.layer.cornerRadius = 10;
    self.layer.borderWidth = 1.0;
    self.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.05].CGColor;
    _label = [UILabel new]; _label.text = title;
    _label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    _label.textColor = C_text(); [self addSubview:_label];
    _toggle = [OllieSwitch new]; _toggle.on = on;
    if (t && a) [_toggle addTarget:t action:a forControlEvents:UIControlEventValueChanged];
    [self addSubview:_toggle]; return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat h = self.bounds.size.height;
    _label.frame = CGRectMake(14, 0, self.bounds.size.width - 76, h);
    _toggle.center = CGPointMake(self.bounds.size.width - 14 - 23, h/2);
}
@end

@interface OllieMenuView : UIView
@property (nonatomic, copy) void (^onClose)(void);
- (instancetype)initWithState:(MenuState*)state;
@end
@implementation OllieMenuView {
    MenuState* _state; UIView* _header;
    NSMutableArray<UIView*>* _tabButtons;
    NSMutableArray<UIView*>* _pages;
    NSInteger _tab;
}
- (instancetype)initWithState:(MenuState*)state {
    if (!(self = [super initWithFrame:CGRectMake(0, 0, 340, 480)])) return nil;
    _state = state; _tab = 0;
    _tabButtons = [NSMutableArray new]; _pages = [NSMutableArray new];
    self.backgroundColor = C_bg(); self.layer.cornerRadius = 18;
    self.layer.borderWidth = 1.0;
    self.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.08].CGColor;
    self.layer.shadowColor = [UIColor blackColor].CGColor;
    self.layer.shadowOpacity = 0.55; self.layer.shadowRadius = 18;
    self.layer.shadowOffset = CGSizeMake(0, 8); self.clipsToBounds = NO;
    [self buildHeader]; [self buildTabs]; [self buildPages];
    [self selectTab:0]; [self loadConfig]; return self;
}
- (void)buildHeader {
    _header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.bounds.size.width, 48)];
    [self addSubview:_header];
    UILabel* title = [UILabel new]; title.text = @"olliE";
    title.font = [UIFont systemFontOfSize:16 weight:UIFontWeightHeavy];
    title.textColor = C_text(); [title sizeToFit];
    title.frame = CGRectMake(16, 14, title.bounds.size.width, 20);
    [_header addSubview:title];
    UILabel* sub = [UILabel new]; sub.text = @"StandKnife";
    sub.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    sub.textColor = C_dim(); [sub sizeToFit];
    sub.frame = CGRectMake(CGRectGetMaxX(title.frame)+8, title.frame.origin.y+4, sub.bounds.size.width, 16);
    [_header addSubview:sub];
    UIButton* close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(self.bounds.size.width-44, 12, 28, 28);
    [close setTitle:@"✕" forState:UIControlStateNormal];
    close.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightHeavy];
    [close setTitleColor:C_dim() forState:UIControlStateNormal];
    [close addTarget:self action:@selector(closeTapped) forControlEvents:UIControlEventTouchUpInside];
    [_header addSubview:close];
    [_header addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
}
- (void)closeTapped { if (self.onClose) self.onClose(); }
- (void)drag:(UIPanGestureRecognizer*)g {
    CGPoint t = [g translationInView:self.superview];
    CGPoint c = self.center;
    self.center = CGPointMake(c.x+t.x, c.y+t.y);
    [g setTranslation:CGPointZero inView:self.superview];
}
- (void)buildTabs {
    CGFloat y = 48, h = 36, x = 12;
    NSArray* names = @[@"ESP", @"AIM", @"CFG"];
    for (NSInteger i = 0; i < names.count; ++i) {
        UILabel* lbl = [UILabel new]; lbl.text = names[i];
        lbl.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
        lbl.textColor = C_dim(); [lbl sizeToFit];
        UIView* tab = [[UIView alloc] initWithFrame:CGRectMake(x, y, lbl.bounds.size.width+24, h)];
        tab.tag = i; tab.layer.cornerRadius = 8;
        [tab addSubview:lbl];
        lbl.frame = CGRectMake((tab.bounds.size.width-lbl.bounds.size.width)/2, (h-lbl.bounds.size.height)/2, lbl.bounds.size.width, lbl.bounds.size.height);
        [tab addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tabTapped:)]];
        [self addSubview:tab]; [_tabButtons addObject:tab];
        x += tab.bounds.size.width+4;
    }
}
- (void)tabTapped:(UITapGestureRecognizer*)g { [self selectTab:g.view.tag]; }
- (void)selectTab:(NSInteger)idx {
    _tab = idx;
    for (NSInteger i = 0; i < _tabButtons.count; ++i) {
        UIView* tab = _tabButtons[i];
        UILabel* lbl = (UILabel*)tab.subviews.firstObject;
        BOOL active = (i == idx);
        tab.backgroundColor = active ? C_card() : [UIColor clearColor];
        lbl.textColor = active ? C_accent() : C_dim();
    }
    for (NSInteger i = 0; i < _pages.count; ++i) _pages[i].hidden = (i != idx);
}
- (void)buildPages {
    CGFloat top = 92, h = self.bounds.size.height - top;
    UIView* p1 = [self buildEspPage];
    UIView* p2 = [self buildAimPage];
    UIView* p3 = [self buildCfgPage];
    for (UIView* p in @[p1, p2, p3]) {
        p.frame = CGRectMake(0, top, self.bounds.size.width, h);
        [self addSubview:p]; [_pages addObject:p];
    }
}
- (UIView*)buildEspPage {
    UIScrollView* scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0,0,self.bounds.size.width,self.bounds.size.height-92)];
    scroll.showsVerticalScrollIndicator = NO;
    scroll.contentInset = UIEdgeInsetsMake(0,12,20,12);
    CGFloat y = 0, w = self.bounds.size.width-24;
    NSArray* toggles = @[@"ESP master", @"Boxes", @"Corner box", @"Names",
                         @"Snaplines", @"HP bar", @"Distance",
                         @"Skeleton", @"VisCheck", @"Draw all"];
    for (NSInteger i = 0; i < toggles.count; ++i) {
        BOOL on = NO;
        switch (i) {
            case 0: on = _state->esp_enabled; break;
            case 1: on = _state->esp_boxes; break;
            case 2: on = _state->esp_corner_box; break;
            case 3: on = _state->esp_names; break;
            case 4: on = _state->esp_lines; break;
            case 5: on = _state->esp_hpbar; break;
            case 6: on = _state->esp_distance; break;
            case 7: on = _state->esp_skeleton; break;
            case 8: on = _state->esp_vischeck; break;
            case 9: on = _state->esp_draw_all; break;
        }
        OllieRow* r = [[OllieRow alloc] initWithTitle:toggles[i] toggle:on target:self action:@selector(espToggle:)];
        r.tag = 100 + i; r.frame = CGRectMake(0, y, w, 50); y += 54;
        [scroll addSubview:r];
    }
    y += 6;
    UILabel* anchorLbl = [UILabel new]; anchorLbl.text = @"Line anchor";
    anchorLbl.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    anchorLbl.textColor = C_dim(); anchorLbl.frame = CGRectMake(0, y, w, 16);
    [scroll addSubview:anchorLbl]; y += 20;
    OllieSegment* anchorSeg = [[OllieSegment alloc] initWithItems:@[@"Top", @"Center", @"Bottom"] selected:_state->esp_line_anchor];
    anchorSeg.tag = 150; anchorSeg.frame = CGRectMake(0, y, w, 32);
    [anchorSeg addTarget:self action:@selector(espAnchorChanged:) forControlEvents:UIControlEventValueChanged];
    [scroll addSubview:anchorSeg]; y += 42;

    OllieSlider* maxDist = [[OllieSlider alloc] initWithTitle:@"Max distance (m)" min:50 max:1000 value:_state->esp_max_dist];
    maxDist.tag = 200;
    maxDist.formatter = ^NSString*(float v){ return [NSString stringWithFormat:@"%.0f m", v]; };
    maxDist.frame = CGRectMake(0, y, w, 44);
    [maxDist addTarget:self action:@selector(espSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [scroll addSubview:maxDist]; y += 54;

    OllieSlider* boxW = [[OllieSlider alloc] initWithTitle:@"Box width" min:0.5f max:2.0f value:_state->esp_box_width];
    boxW.tag = 201;
    boxW.formatter = ^NSString*(float v){ return [NSString stringWithFormat:@"%.2fx", v]; };
    boxW.frame = CGRectMake(0, y, w, 44);
    [boxW addTarget:self action:@selector(espSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [scroll addSubview:boxW]; y += 54;

    OllieSlider* boxH = [[OllieSlider alloc] initWithTitle:@"Box height" min:0.5f max:2.0f value:_state->esp_box_height];
    boxH.tag = 202;
    boxH.formatter = ^NSString*(float v){ return [NSString stringWithFormat:@"%.2fx", v]; };
    boxH.frame = CGRectMake(0, y, w, 44);
    [boxH addTarget:self action:@selector(espSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [scroll addSubview:boxH]; y += 54;

    OllieSlider* lineW = [[OllieSlider alloc] initWithTitle:@"Line width" min:0.5f max:4.0f value:_state->esp_line_width];
    lineW.tag = 203;
    lineW.formatter = ^NSString*(float v){ return [NSString stringWithFormat:@"%.1f px", v]; };
    lineW.frame = CGRectMake(0, y, w, 44);
    [lineW addTarget:self action:@selector(espSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [scroll addSubview:lineW]; y += 54;

    scroll.contentSize = CGSizeMake(self.bounds.size.width, y);
    return scroll;
}
- (void)espToggle:(OllieSwitch*)sw {
    OllieRow* row = (OllieRow*)sw.superview;
    switch (row.tag) {
        case 100: _state->esp_enabled = sw.on; break;
        case 101: _state->esp_boxes = sw.on; break;
        case 102: _state->esp_corner_box = sw.on; break;
        case 103: _state->esp_names = sw.on; break;
        case 104: _state->esp_lines = sw.on; break;
        case 105: _state->esp_hpbar = sw.on; break;
        case 106: _state->esp_distance = sw.on; break;
        case 107: _state->esp_skeleton = sw.on; break;
        case 108: _state->esp_vischeck = sw.on; break;
        case 109: _state->esp_draw_all = sw.on; break;
    }
    [self saveConfig];
}
- (void)espAnchorChanged:(OllieSegment*)seg {
    _state->esp_line_anchor = (int)seg.selectedIndex;
    [self saveConfig];
}
- (void)espSliderChanged:(OllieSlider*)s {
    switch (s.tag) {
        case 200: _state->esp_max_dist = s.value; break;
        case 201: _state->esp_box_width = s.value; break;
        case 202: _state->esp_box_height = s.value; break;
        case 203: _state->esp_line_width = s.value; break;
    }
    [self saveConfig];
}
- (UIView*)buildAimPage {
    UIScrollView* scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0,0,self.bounds.size.width,self.bounds.size.height-92)];
    scroll.showsVerticalScrollIndicator = NO;
    scroll.contentInset = UIEdgeInsetsMake(0,12,20,12);
    CGFloat y = 0, w = self.bounds.size.width-24;
    NSArray* toggles = @[@"Aimbot master", @"Team check", @"Visible only",
                         @"Hold to aim", @"Prediction", @"Triggerbot"];
    for (NSInteger i = 0; i < toggles.count; ++i) {
        BOOL on = NO;
        switch (i) {
            case 0: on = _state->aim_enabled; break;
            case 1: on = _state->aim_team_check; break;
            case 2: on = _state->aim_visible_only; break;
            case 3: on = _state->aim_hold; break;
            case 4: on = _state->aim_prediction; break;
            case 5: on = _state->aim_triggerbot; break;
        }
        OllieRow* r = [[OllieRow alloc] initWithTitle:toggles[i] toggle:on target:self action:@selector(aimToggle:)];
        r.tag = 300 + i; r.frame = CGRectMake(0, y, w, 50); y += 54;
        [scroll addSubview:r];
    }
    y += 6;
    UILabel* hbLbl = [UILabel new]; hbLbl.text = @"Hitbox";
    hbLbl.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    hbLbl.textColor = C_dim(); hbLbl.frame = CGRectMake(0, y, w, 16);
    [scroll addSubview:hbLbl]; y += 20;
    OllieSegment* hbSeg = [[OllieSegment alloc] initWithItems:@[@"Head", @"Chest", @"Neck"] selected:_state->aim_hitbox];
    hbSeg.tag = 350; hbSeg.frame = CGRectMake(0, y, w, 32);
    [hbSeg addTarget:self action:@selector(aimHitboxChanged:) forControlEvents:UIControlEventValueChanged];
    [scroll addSubview:hbSeg]; y += 42;

    OllieSlider* fov = [[OllieSlider alloc] initWithTitle:@"FOV (deg)" min:1 max:90 value:_state->aim_fov];
    fov.tag = 400;
    fov.formatter = ^NSString*(float v){ return [NSString stringWithFormat:@"%.1f°", v]; };
    fov.frame = CGRectMake(0, y, w, 44);
    [fov addTarget:self action:@selector(aimSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [scroll addSubview:fov]; y += 54;

    OllieSlider* smooth = [[OllieSlider alloc] initWithTitle:@"Smoothing" min:1 max:20 value:_state->aim_smooth];
    smooth.tag = 401;
    smooth.formatter = ^NSString*(float v){ return [NSString stringWithFormat:@"%.1f", v]; };
    smooth.frame = CGRectMake(0, y, w, 44);
    [smooth addTarget:self action:@selector(aimSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [scroll addSubview:smooth]; y += 54;

    OllieSlider* maxDeg = [[OllieSlider alloc] initWithTitle:@"Max deg/tick" min:5 max:90 value:_state->aim_max_deg_tick];
    maxDeg.tag = 402;
    maxDeg.formatter = ^NSString*(float v){ return [NSString stringWithFormat:@"%.0f°", v]; };
    maxDeg.frame = CGRectMake(0, y, w, 44);
    [maxDeg addTarget:self action:@selector(aimSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [scroll addSubview:maxDeg]; y += 54;

    OllieSlider* pred = [[OllieSlider alloc] initWithTitle:@"Prediction scale" min:0.0f max:1.5f value:_state->aim_pred_scale];
    pred.tag = 403;
    pred.formatter = ^NSString*(float v){ return [NSString stringWithFormat:@"%.2f", v]; };
    pred.frame = CGRectMake(0, y, w, 44);
    [pred addTarget:self action:@selector(aimSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [scroll addSubview:pred]; y += 54;

    OllieSlider* delay = [[OllieSlider alloc] initWithTitle:@"Trigger delay (ms)" min:0 max:300 value:_state->aim_trigger_delay];
    delay.tag = 404;
    delay.formatter = ^NSString*(float v){ return [NSString stringWithFormat:@"%.0f ms", v]; };
    delay.frame = CGRectMake(0, y, w, 44);
    [delay addTarget:self action:@selector(aimSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [scroll addSubview:delay]; y += 54;

    scroll.contentSize = CGSizeMake(self.bounds.size.width, y);
    return scroll;
}
- (void)aimToggle:(OllieSwitch*)sw {
    OllieRow* row = (OllieRow*)sw.superview;
    switch (row.tag) {
        case 300: _state->aim_enabled = sw.on; break;
        case 301: _state->aim_team_check = sw.on; break;
        case 302: _state->aim_visible_only = sw.on; break;
        case 303: _state->aim_hold = sw.on; break;
        case 304: _state->aim_prediction = sw.on; break;
        case 305: _state->aim_triggerbot = sw.on; break;
    }
    [self saveConfig];
}
- (void)aimHitboxChanged:(OllieSegment*)seg {
    _state->aim_hitbox = (int)seg.selectedIndex;
    [self saveConfig];
}
- (void)aimSliderChanged:(OllieSlider*)s {
    switch (s.tag) {
        case 400: _state->aim_fov = s.value; break;
        case 401: _state->aim_smooth = s.value; break;
        case 402: _state->aim_max_deg_tick = s.value; break;
        case 403: _state->aim_pred_scale = s.value; break;
        case 404: _state->aim_trigger_delay = s.value; break;
    }
    [self saveConfig];
}
- (UIView*)buildCfgPage {
    UIView* v = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.bounds.size.width, self.bounds.size.height-92)];
    CGFloat w = self.bounds.size.width-24, y = 0;
    NSArray* buttons = @[@"Save config", @"Reload config", @"Reset defaults"];
    SEL sels[3] = {@selector(saveConfig), @selector(loadConfig), @selector(resetDefaults)};
    for (NSInteger i = 0; i < buttons.count; ++i) {
        UIButton* b = [UIButton buttonWithType:UIButtonTypeSystem];
        b.frame = CGRectMake(12, y, w, 46);
        b.backgroundColor = C_card(); b.layer.cornerRadius = 10;
        b.layer.borderWidth = 1.0;
        b.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.05].CGColor;
        [b setTitle:buttons[i] forState:UIControlStateNormal];
        [b setTitleColor:C_text() forState:UIControlStateNormal];
        b.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        [b addTarget:self action:sels[i] forControlEvents:UIControlEventTouchUpInside];
        [v addSubview:b]; y += 54;
    }
    UILabel* hint = [UILabel new];
    hint.text = @"Config: Documents/ollie_cfg.json";
    hint.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
    hint.textColor = C_dim();
    hint.frame = CGRectMake(12, y + 6, w, 16);
    [v addSubview:hint];
    return v;
}
- (NSString*)cfgPath {
    NSArray* dirs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    return [dirs.firstObject stringByAppendingPathComponent:@"ollie_cfg.json"];
}
- (void)saveConfig {
    NSDictionary* d = @{
        @"esp_enabled":  @(_state->esp_enabled),
        @"esp_boxes":    @(_state->esp_boxes),
        @"esp_corner_box": @(_state->esp_corner_box),
        @"esp_names":    @(_state->esp_names),
        @"esp_lines":    @(_state->esp_lines),
        @"esp_line_anchor": @(_state->esp_line_anchor),
        @"esp_hpbar":    @(_state->esp_hpbar),
        @"esp_distance": @(_state->esp_distance),
        @"esp_skeleton": @(_state->esp_skeleton),
        @"esp_vischeck": @(_state->esp_vischeck),
        @"esp_draw_all": @(_state->esp_draw_all),
        @"esp_max_dist": @(_state->esp_max_dist),
        @"esp_box_width": @(_state->esp_box_width),
        @"esp_box_height": @(_state->esp_box_height),
        @"esp_line_width": @(_state->esp_line_width),
        @"aim_enabled":  @(_state->aim_enabled),
        @"aim_fov":      @(_state->aim_fov),
        @"aim_smooth":   @(_state->aim_smooth),
        @"aim_hitbox":   @(_state->aim_hitbox),
        @"aim_team_check": @(_state->aim_team_check),
        @"aim_visible_only": @(_state->aim_visible_only),
        @"aim_hold":     @(_state->aim_hold),
        @"aim_max_deg_tick": @(_state->aim_max_deg_tick),
        @"aim_prediction": @(_state->aim_prediction),
        @"aim_pred_scale": @(_state->aim_pred_scale),
        @"aim_triggerbot": @(_state->aim_triggerbot),
        @"aim_trigger_delay": @(_state->aim_trigger_delay),
    };
    NSData* data = [NSJSONSerialization dataWithJSONObject:d options:NSJSONWritingPrettyPrinted error:nil];
    [data writeToFile:[self cfgPath] atomically:YES];
}
- (void)loadConfig {
    NSData* data = [NSData dataWithContentsOfFile:[self cfgPath]];
    if (!data) return;
    NSDictionary* d = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    if (![d isKindOfClass:NSDictionary.class]) return;
    _state->esp_enabled    = [d[@"esp_enabled"] boolValue];
    _state->esp_boxes      = [d[@"esp_boxes"] boolValue];
    _state->esp_corner_box = [d[@"esp_corner_box"] boolValue];
    _state->esp_names      = [d[@"esp_names"] boolValue];
    _state->esp_lines      = [d[@"esp_lines"] boolValue];
    _state->esp_line_anchor= [d[@"esp_line_anchor"] intValue];
    _state->esp_hpbar      = [d[@"esp_hpbar"] boolValue];
    _state->esp_distance   = [d[@"esp_distance"] boolValue];
    _state->esp_skeleton   = [d[@"esp_skeleton"] boolValue];
    _state->esp_vischeck   = [d[@"esp_vischeck"] boolValue];
    _state->esp_draw_all   = [d[@"esp_draw_all"] boolValue];
    _state->esp_max_dist   = [d[@"esp_max_dist"] floatValue];
    _state->esp_box_width  = [d[@"esp_box_width"] floatValue];
    _state->esp_box_height = [d[@"esp_box_height"] floatValue];
    _state->esp_line_width = [d[@"esp_line_width"] floatValue];
    _state->aim_enabled    = [d[@"aim_enabled"] boolValue];
    _state->aim_fov        = [d[@"aim_fov"] floatValue];
    _state->aim_smooth     = [d[@"aim_smooth"] floatValue];
    _state->aim_hitbox     = [d[@"aim_hitbox"] intValue];
    _state->aim_team_check = [d[@"aim_team_check"] boolValue];
    _state->aim_visible_only = [d[@"aim_visible_only"] boolValue];
    _state->aim_hold       = [d[@"aim_hold"] boolValue];
    _state->aim_max_deg_tick = [d[@"aim_max_deg_tick"] floatValue];
    _state->aim_prediction = [d[@"aim_prediction"] boolValue];
    _state->aim_pred_scale = [d[@"aim_pred_scale"] floatValue];
    _state->aim_triggerbot = [d[@"aim_triggerbot"] boolValue];
    _state->aim_trigger_delay = [d[@"aim_trigger_delay"] floatValue];
    [self rebuildControlsFromState];
}
- (void)resetDefaults {
    _state->esp_enabled = true; _state->esp_boxes = true; _state->esp_corner_box = false;
    _state->esp_names = false; _state->esp_lines = false; _state->esp_line_anchor = 0;
    _state->esp_hpbar = true; _state->esp_distance = false; _state->esp_skeleton = false;
    _state->esp_vischeck = false; _state->esp_draw_all = false;
    _state->esp_max_dist = 300.0f; _state->esp_box_width = 1.0f;
    _state->esp_box_height = 1.0f; _state->esp_line_width = 1.5f;
    _state->aim_enabled = false; _state->aim_fov = 15.0f; _state->aim_smooth = 4.0f;
    _state->aim_hitbox = 0; _state->aim_team_check = true; _state->aim_visible_only = true;
    _state->aim_hold = false; _state->aim_max_deg_tick = 30.0f;
    _state->aim_prediction = false; _state->aim_pred_scale = 0.5f;
    _state->aim_triggerbot = false; _state->aim_trigger_delay = 50.0f;
    [self rebuildControlsFromState];
    [self saveConfig];
}
- (void)rebuildControlsFromState {
    for (UIView* p in _pages) [p removeFromSuperview];
    [_pages removeAllObjects];
    [self buildPages];
    [self selectTab:_tab];
}
@end

@interface OllieMenu : NSObject
+ (instancetype)shared;
- (void)show; - (void)hide;
- (MenuState*)state;
@end
@implementation OllieMenu {
    UIWindow* _window; OllieMenuView* _menu; UIButton* _fab; BOOL _attached;
}
+ (instancetype)shared {
    static OllieMenu* inst; static dispatch_once_t once;
    dispatch_once(&once, ^{ inst = [OllieMenu new]; });
    return inst;
}
- (MenuState*)state { return &g_state; }
- (void)attach {
    if (_attached) return; _attached = YES;
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindowScene* scene = nil;
        for (UIScene* s in UIApplication.sharedApplication.connectedScenes) {
            if ([s isKindOfClass:UIWindowScene.class]) { scene = (UIWindowScene*)s; break; }
        }
        _window = scene ? [[UIWindow alloc] initWithWindowScene:scene]
                        : [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
        _window.windowLevel = UIWindowLevelAlert + 1;
        _window.backgroundColor = [UIColor clearColor];
        _window.rootViewController = [UIViewController new];
        _window.hidden = NO;
        _menu = [[OllieMenuView alloc] initWithState:&g_state];
        _menu.center = CGPointMake(_window.bounds.size.width/2, _window.bounds.size.height/2);
        _menu.onClose = ^{ [self hide]; };
        [_window addSubview:_menu];
        _fab = [UIButton buttonWithType:UIButtonTypeSystem];
        _fab.frame = CGRectMake(_window.bounds.size.width - 64, 60, 48, 48);
        _fab.backgroundColor = C_accent();
        _fab.layer.cornerRadius = 24;
        _fab.layer.shadowColor = [UIColor blackColor].CGColor;
        _fab.layer.shadowOpacity = 0.4; _fab.layer.shadowRadius = 8;
        _fab.layer.shadowOffset = CGSizeMake(0, 3);
        [_fab setTitle:@"ol" forState:UIControlStateNormal];
        [_fab setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        _fab.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightHeavy];
        [_fab addTarget:self action:@selector(fabTapped) forControlEvents:UIControlEventTouchUpInside];
        [_window addSubview:_fab];
        _menu.hidden = !g_state.menu_open;
    });
}
- (void)fabTapped { g_state.menu_open = !g_state.menu_open; _menu.hidden = !g_state.menu_open; }
- (void)show { g_state.menu_open = YES; _menu.hidden = NO; }
- (void)hide { g_state.menu_open = NO; _menu.hidden = YES; }
@end

extern "C" void OllieMenuInstall(void) { [[OllieMenu shared] attach]; }
extern "C" void OllieMenuToggle(void) {
    OllieMenu* m = [OllieMenu shared];
    if (g_state.menu_open) [m hide]; else [m show];
}
extern "C" MenuState* OllieMenuState(void) { return [[OllieMenu shared] state]; }
