import SwiftUI
import SwiftData
import PhotosUI

struct GarageView: View {
    @Environment(\.modelContext) private var ctx
    @Query(sort: \Vehicle.createdAt) private var vehicles: [Vehicle]
    @State private var onlyFavorites = false
    @State private var showAdd = false

    private var shown: [Vehicle] { onlyFavorites ? vehicles.filter(\.isFavorite) : vehicles }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    Picker("Filter", selection: $onlyFavorites) {
                        Text("All Cars").tag(false)
                        Text("Favorites").tag(true)
                    }
                    .pickerStyle(.segmented)

                    ForEach(shown) { v in card(v) }

                    Button { showAdd = true } label: {
                        Label("Add Vehicle", systemImage: "plus.circle.fill")
                            .font(.headline).foregroundStyle(Theme.accent)
                            .frame(maxWidth: .infinity)
                            .glassCard()
                    }
                }
                .padding()
            }
            .screenBackground()
            .navigationTitle("Garage")
            .toolbar {
                Button { showAdd = true } label: { Image(systemName: "plus") }
            }
            .sheet(isPresented: $showAdd) { AddVehicleView() }
        }
    }

    private func card(_ v: Vehicle) -> some View {
        HStack(spacing: 14) {
            Group {
                if let data = v.photoData, let img = UIImage(data: data) {
                    Image(uiImage: img).resizable().scaledToFill()
                } else {
                    Image(systemName: "car.side.fill").font(.system(size: 40)).foregroundStyle(Color(hex: v.colorHex))
                }
            }
            .frame(width: 100, height: 64)
            .background(Color.black.opacity(0.25))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 3) {
                Text(v.name).font(.headline)
                Text(v.subtitle).font(.caption).foregroundStyle(Theme.secondary)
                Label(Fmt.miles(v.totalMeters), systemImage: "speedometer")
                    .font(.subheadline).foregroundStyle(Theme.secondary)
            }
            Spacer()
            Button { v.isFavorite.toggle() } label: {
                Image(systemName: v.isFavorite ? "star.fill" : "star")
                    .foregroundStyle(Theme.accent)
            }
        }
        .foregroundStyle(.white)
        .glassCard()
        .contextMenu {
            Button("Delete", role: .destructive) { ctx.delete(v) }
        }
    }
}

struct AddVehicleView: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var make = ""
    @State private var model = ""
    @State private var customModel = ""
    @State private var customMake = ""
    @State private var year = Calendar.current.component(.year, from: .now)
    @State private var color = Color.blue
    @State private var pickerItem: PhotosPickerItem?
    @State private var photo: Data?

    private let makeOptions = ["Acura", "Audi", "BMW", "Buick", "Cadillac", "Chevrolet", "Chrysler", "Dodge", "Ford", "GMC", "Honda", "Hyundai", "Infiniti", "Jeep", "Kia", "Lexus", "Lincoln", "Mazda", "Mercedes-Benz", "Mitsubishi", "Nissan", "Porsche", "Ram", "Subaru", "Tesla", "Toyota", "Volkswagen", "Volvo"]
    private var modelOptions: [String] {
        switch make {
        case "Chevrolet": return ["Camaro", "Corvette", "Cruze", "Equinox", "Impala", "Malibu", "Silverado", "Tahoe", "Traverse"]
        case "Ford": return ["Bronco", "Escape", "Explorer", "F-150", "Focus", "Fusion", "Mustang", "Ranger"]
        case "Toyota": return ["4Runner", "Camry", "Corolla", "Highlander", "Prius", "RAV4", "Tacoma", "Tundra"]
        case "Honda": return ["Accord", "Civic", "CR-V", "Odyssey", "Pilot"]
        case "BMW": return ["2 Series", "3 Series", "4 Series", "5 Series", "M3", "M4", "X3", "X5"]
        case "Dodge": return ["Challenger", "Charger", "Durango", "Journey"]
        case "Jeep": return ["Cherokee", "Compass", "Gladiator", "Grand Cherokee", "Wrangler"]
        case "Nissan": return ["Altima", "Frontier", "Maxima", "Murano", "Rogue", "Sentra"]
        default: return []
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Vehicle") {
                    TextField("Nickname (optional)", text: $name)
                    Picker("Make", selection: $make) {
                        Text("Select make").tag("")
                        ForEach(makeOptions, id: \.self) { Text($0).tag($0) }
                        Text("Other / custom").tag("Other")
                    }
                    .onChange(of: make) { _, _ in model = ""; customModel = "" }
                    if make == "Other" { TextField("Enter make", text: $customMake) }
                    if modelOptions.isEmpty {
                        TextField("Model", text: $customModel)
                    } else {
                        Picker("Model", selection: $model) {
                            Text("Select model").tag("")
                            ForEach(modelOptions, id: \.self) { Text($0).tag($0) }
                            Text("Other / custom").tag("Other")
                        }
                        if model == "Other" { TextField("Enter model", text: $customModel) }
                    }
                    Picker("Year", selection: $year) {
                        ForEach((1950...Calendar.current.component(.year, from: .now) + 1).reversed(), id: \.self) { Text(String($0)).tag($0) }
                    }
                    ColorPicker("Color", selection: $color)
                }
                Section("Photo (optional)") {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label(photo == nil ? "Choose photo" : "Change photo", systemImage: "photo")
                    }
                    if let photo, let img = UIImage(data: photo) {
                        Image(uiImage: img).resizable().scaledToFit().frame(maxHeight: 120)
                    }
                }
            }
            .navigationTitle("Add Vehicle")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.disabled(make.isEmpty || (make == "Other" ? customMake.isEmpty : (model.isEmpty && customModel.isEmpty)))
                }
            }
            .onChange(of: pickerItem) { _, item in
                Task {
                    if let data = try? await item?.loadTransferable(type: Data.self),
                       let ui = UIImage(data: data) {
                        photo = ui.jpegData(compressionQuality: 0.7)
                    }
                }
            }
        }
    }

    private func save() {
        let finalMake = make == "Other" ? customMake : make
        let finalModel = model == "Other" || model.isEmpty ? customModel : model
        let display = name.isEmpty ? "\(finalMake) \(finalModel)".trimmingCharacters(in: .whitespaces) : name
        ctx.insert(Vehicle(name: display, make: finalMake, model: finalModel, year: year, colorHex: color.hexString, photoData: photo))
        try? ctx.save()
        dismiss()
    }
}
