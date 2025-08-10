
import SwiftUI
import PhotosUI

final class PhotoService: ObservableObject {
    @Published var pickerItems: [PhotosPickerItem] = []
    @Published var imagesData: [Data] = []
    
    func loadSelected() {
        Task {
            var out: [Data] = []
            for item in pickerItems {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    if let img = UIImage(data: data),
                       let jpeg = img.jpegData(compressionQuality: 0.7) {
                        out.append(jpeg)
                    }
                }
            }
            await MainActor.run { self.imagesData = out }
        }
    }
}
