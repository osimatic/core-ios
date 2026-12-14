import Foundation

// Listener notified when a view has to refresh its content (equivalent of core-android listener.UpdateListener)
public protocol UpdateListener: AnyObject {
	func update()
}
