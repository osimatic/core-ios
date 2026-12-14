import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Objet d'état d'un document unique joint : une photo prise avec l'appareil ou un fichier PDF.
///
/// Le document joint est exposé via `getDocumentData()`, sous forme de data URI base64. Voir [fileImporter](https://developer.apple.com/documentation/swiftui/view/fileimporter(ispresented:allowedcontenttypes:oncompletion:)).
public class DocumentPicker: ObservableObject {
	@Published public var image: UIImage? = nil
	@Published public var pdfData: Data? = nil
	@Published public var pdfFileName: String? = nil

	private var onDocumentChangedListener: (() -> Void)? = nil

	public init() {}

	/// Retourne `true` si une photo ou un fichier PDF est joint
	public func hasDocument() -> Bool {
		return image != nil || pdfData != nil
	}

	/// Retourne le document sous forme de data URI (JPEG pour une photo, PDF sinon), ou `nil` s'il n'y en a pas
	public func getDocumentData() -> String? {
		if let pdfData = pdfData {
			return "data:application/pdf;base64," + pdfData.base64EncodedString()
		}
		if let image = image {
			return Image.convertImageToBase64String(image)
		}
		return nil
	}

	/// Retire la photo et le fichier PDF joints
	public func reset() {
		image = nil
		pdfData = nil
		pdfFileName = nil
		notifyDocumentChanged()
	}

	public func setOnDocumentChangedListener(_ listener: @escaping () -> Void) {
		self.onDocumentChangedListener = listener
	}

	func notifyDocumentChanged() {
		onDocumentChangedListener?()
	}
}

/// Vue permettant de choisir ou de modifier le document d'un `DocumentPicker`, par photo ou par fichier PDF.
public struct DocumentPickerView: View {
	@ObservedObject private var picker: DocumentPicker

	private let choiceTitle: String
	private let takePhotoText: String
	private let choosePdfText: String
	private let noDocumentText: String
	private let pdfSelectedFormat: String
	private let addText: String
	private let editText: String
	private let deleteText: String
	private let cancelText: String

	@State private var showChoice: Bool = false
	@State private var showImagePicker: Bool = false
	@State private var showPdfPicker: Bool = false

	/// - Parameters:
	///   - pdfSelectedFormat: un format avec un `%@` pour le nom du fichier PDF, par exemple `"PDF : %@"`
	public init(picker: DocumentPicker, choiceTitle: String, takePhotoText: String, choosePdfText: String, noDocumentText: String, pdfSelectedFormat: String, addText: String, editText: String, deleteText: String, cancelText: String) {
		self.picker = picker
		self.choiceTitle = choiceTitle
		self.takePhotoText = takePhotoText
		self.choosePdfText = choosePdfText
		self.noDocumentText = noDocumentText
		self.pdfSelectedFormat = pdfSelectedFormat
		self.addText = addText
		self.editText = editText
		self.deleteText = deleteText
		self.cancelText = cancelText
	}

	public var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			if let fileName = picker.pdfFileName {
				Text(String(format: pdfSelectedFormat, fileName))
			}
			else if let img = picker.image {
				PhotoView(img, maxHeight: 150)
			}
			else {
				Text(noDocumentText)
			}

			HStack {
				Button(picker.hasDocument() ? editText : addText) { showChoice = true }
				if picker.hasDocument() {
					Button(deleteText, role: .destructive) { picker.reset() }
				}
			}
		}
		.confirmationDialog(choiceTitle, isPresented: $showChoice, titleVisibility: .visible) {
			Button(takePhotoText) { showImagePicker = true }
			Button(choosePdfText) { showPdfPicker = true }
			Button(cancelText, role: .cancel) { }
		}
		.sheet(isPresented: $showImagePicker) {
			CameraPickerView(image: Binding(get: { picker.image }, set: { newImage in
				picker.image = newImage
				if newImage != nil {
					picker.pdfData = nil
					picker.pdfFileName = nil
				}
				picker.notifyDocumentChanged()
			}))
		}
		.fileImporter(isPresented: $showPdfPicker, allowedContentTypes: [UTType.pdf]) { result in
			if case .success(let url) = result {
				loadPdf(url)
			}
		}
	}

	private func loadPdf(_ url: URL) {
		let hasAccess = url.startAccessingSecurityScopedResource()
		defer {
			if hasAccess {
				url.stopAccessingSecurityScopedResource()
			}
		}
		guard let data = try? Data(contentsOf: url) else {
			return
		}
		picker.pdfData = data
		picker.pdfFileName = url.lastPathComponent
		picker.image = nil
		picker.notifyDocumentChanged()
	}
}
