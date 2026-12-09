//
//  JRCodableJSON.swift
//  JRUtility
//
//  Created by Asises on 2022/6/21.
//
import SmartCodable

public protocol JRCodableJSON: SmartCodableX {
    
}

public protocol JRCaseDefaultable: SmartCaseDefaultable { }

public protocol JRAssociatedEnumerable: SmartAssociatedEnumerable { }

struct ResponseModel: JRCodableJSON {
    @SmartAny
    var data: Any?
    var errMsg: String { msg }
    var msg: String = ""
    var code: Int = 0
}
