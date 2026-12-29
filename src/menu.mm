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
    max
