import SmartCodable

public protocol JRCodableJSON: SmartDecodable, SmartEncodable {}
public protocol JRCaseDefaultable: SmartCaseDefaultable {}
public protocol JRAssociatedEnumerable: SmartAssociatedEnumerable {}

extension Bool: @retroactive SmartDecodable, @retroactive SmartEncodable {}
extension String: @retroactive SmartDecodable, @retroactive SmartEncodable {}
extension Int: @retroactive SmartDecodable, @retroactive SmartEncodable {}
extension Double: @retroactive SmartDecodable, @retroactive SmartEncodable {}
