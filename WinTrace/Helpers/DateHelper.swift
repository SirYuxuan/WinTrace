//
//  DateHelper.swift
//  WinTrace
//
//  Created by Sir丶雨轩 on 2026/2/16.
//

import Foundation

/// 中文日期格式化工具
struct DateHelper {
    
    /// 中文区域设置
    private static let zhLocale = Locale(identifier: "zh_CN")
    
    /// M月d日 HH:mm  →  2月15日 14:30
    static let monthDayTime: DateFormatter = {
        let f = DateFormatter()
        f.locale = zhLocale
        f.dateFormat = "M月d日 HH:mm"
        return f
    }()
    
    /// M月d日  →  2月15日
    static let monthDay: DateFormatter = {
        let f = DateFormatter()
        f.locale = zhLocale
        f.dateFormat = "M月d日"
        return f
    }()
    
    /// HH:mm  →  14:30
    static let hourMinute: DateFormatter = {
        let f = DateFormatter()
        f.locale = zhLocale
        f.dateFormat = "HH:mm"
        return f
    }()
    
    /// HH:mm:ss →  14:30:05
    static let hourMinuteSecond: DateFormatter = {
        let f = DateFormatter()
        f.locale = zhLocale
        f.dateFormat = "HH:mm:ss"
        return f
    }()
    
    /// 周几  →  周六
    static let weekday: DateFormatter = {
        let f = DateFormatter()
        f.locale = zhLocale
        f.dateFormat = "EEEE"
        return f
    }()
    
    /// 短周  →  周六
    static let weekdayShort: DateFormatter = {
        let f = DateFormatter()
        f.locale = zhLocale
        f.dateFormat = "EEE"
        return f
    }()
    
    /// yyyy年M月d日  →  2026年2月15日
    static let fullDate: DateFormatter = {
        let f = DateFormatter()
        f.locale = zhLocale
        f.dateFormat = "yyyy年M月d日"
        return f
    }()
    
    /// yyyy年M月d日 EEEE HH:mm  →  2026年2月15日 星期六 14:30
    static let fullDateTime: DateFormatter = {
        let f = DateFormatter()
        f.locale = zhLocale
        f.dateFormat = "yyyy年M月d日 EEEE HH:mm"
        return f
    }()
    
    /// yyyy年M月  →  2026年2月
    static let yearMonth: DateFormatter = {
        let f = DateFormatter()
        f.locale = zhLocale
        f.dateFormat = "yyyy年M月"
        return f
    }()
}

extension Date {
    func zhMonthDayTime() -> String { DateHelper.monthDayTime.string(from: self) }
    func zhMonthDay() -> String { DateHelper.monthDay.string(from: self) }
    func zhHourMinute() -> String { DateHelper.hourMinute.string(from: self) }
    func zhHourMinuteSecond() -> String { DateHelper.hourMinuteSecond.string(from: self) }
    func zhWeekday() -> String { DateHelper.weekday.string(from: self) }
    func zhWeekdayShort() -> String { DateHelper.weekdayShort.string(from: self) }
    func zhFullDate() -> String { DateHelper.fullDate.string(from: self) }
    func zhFullDateTime() -> String { DateHelper.fullDateTime.string(from: self) }
    func zhYearMonth() -> String { DateHelper.yearMonth.string(from: self) }
}
