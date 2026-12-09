# Apelurile C++ refuzate de punte într-o rulare Preview (GG-ISS-032, 09.12.2026 14:02)

Sursa: proba GG-USDZ-Punte r2, pasul 3 (construire de probă 09 + T-REFUZ-LISTA, nelivrată). Raportul complet pe iMac: `GG-ETAPA2/usdz/punte-20261209-135856/keep/refuzuri.txt` (nume) și `refuzuri-demangled.txt`.

Toate cele **206** importuri vin din aceeași bibliotecă nativă, `/usr/lib/usd/libusd_ms.dylib` (OpenUSD, cu MaterialX și OpenVDB în ea), și sunt cerute de imaginile oaspete CoreUSDEdit, SpatialSync și _SpatialPreview_USDKit.

| Bibliotecă (spațiu de nume) | Importuri refuzate |
|---|---|
| MaterialX | 104 |
| OpenUSD (pxr) | 90 |
| OpenVDB | 12 |

| Familie (o funcție poate fi în mai multe) | Câte |
|---|---|
| primește `const std::string&` | ~150 |
| întoarce `std::string` prin valoare | 15 |
| întoarce `const std::string&` (șir nativ citit de codul oaspete) | 16 |
| primește `std::function` (ex. `HfPluginRegistry::_SetFactory`, căderea de la 14:02) | 12 |
| containere de șiruri (`vector`, `map`, `set`, `unordered_map`) și `VtDictionary` | ~10 |
| scrie un șir prin `std::string*` / `std::string&` | 6 |

## De ce nu o punte apel cu apel

OpenUSD ține `std::string` în propriile obiecte (reprezentarea unui `TfToken`, `SdfAssetPath`, `VtValue`, `VtDictionary`), iar clienții lui citesc aceste șiruri cu cod inline compilat în ei (`TfToken::GetText`, `GetString`). Un libusd_ms nativ dă codului oaspete șiruri în aranjamentul x86_64, pe care codul oaspete le citește în aranjamentul arm64. Aceste citiri nu trec prin niciun apel, deci nicio punte nu le poate converti, oricâte funcții ar tipiza.

## Reparația sistemică: patch 10, GG-CORE-USD-GUEST r1

OpenUSD (`/usr/lib/usd/`) și fiecare imagine din cache-ul arm64e construită pe el (dependențe tari sau re-exportate care ajung la `/usr/lib/usd/`) rulează ca cod oaspete pentru codul oaspete, cum rulează deja libc++. Toate cele 206 apeluri devin apeluri arm64 către arm64, fără conversie. Granița rămâne la interfețele C, ObjC și Swift pe care puntea le duce deja. Nu se aplică dacă copia nativă e deja încărcată în proces. Comutator de izolare: `GG_USD_GUEST_DISABLE=1`.

## Lista completă, pe biblioteci

### OpenUSD (pxr)

- `std::vector<std::string, std::allocator<std::basic_string<char, std::char_traits<char>, std::allocator`
- `pxr::SdfPayload::SdfPayload(std::string const&, pxr::SdfPath const&, `
- `pxr::SdfZipFile::Open(std::string const&)`
- `pxr::UsdZipFile::Open(std::string const&)`
- `pxr::SdfCopySpec(pxr::TfWeakPtr<pxr::SdfLayer> const&, pxr::SdfPath const&, pxrInter`
- `pxr::UsdGeomMesh::ValidateTopology(pxr::VtArray<int> const&, pxr::VtArray<int> const&, unsigned long, std::b`
- `pxr::UsdPayloads::AddPayload(std::string const&, pxr::SdfLayerOffset `
- `pxr::SdfAssetPath::SdfAssetPath(std::string const&)`
- `pxr::SdfAssetPath::SdfAssetPath(std::string const&, std::basic_string<char, std::char_tr`
- `pxr::SdfReference::SdfReference(std::string const&, pxr::SdfPath cons`
- `pxr::VtDictionary::find(std::string const&)`
- `pxr::HdRenderIndex::New(pxr::HdRenderDelegate*, std::vector<pxr::HdDriver*, std::allocator<pxrInternal_`
- `pxr::SdfFileFormat::FindByExtension(std::string const&, std::basic_string<char, std::cha`
- `pxr::SdfFileFormat::FormatSupportsWriting(std::string const&, std::basic_string<char, std::__`
- `pxr::UsdReferences::AddReference(std::string const&, pxr::SdfLayerOff`
- `pxr::UsdVariantSet::SetVariantSelection(std::string const&)`
- `pxr::TfGetExtension(std::string const&)`
- `pxr::HfPluginRegistry::_SetFactory(pxr::TfType&, std::function<pxr::HfPluginBase* ()>&)`
- `pxr::SdfZipFileWriter::AddBufferAsFile(char const*, unsigned long, std::string const&, unsigned sh`
- `pxr::SdfZipFileWriter::CreateNew(std::string const&)`
- `pxr::TfIsRelativePath(std::string const&)`
- `pxr::UsdZipFileWriter::AddFile(std::string const&, std::basic_string<char, std::char_tra`
- `pxr::UsdZipFileWriter::CreateNew(std::string const&)`
- `pxr::AaplBinUtilsCrush(pxr::TfRefPtr<pxr::UsdStage>, std::basic_string<char, std::char_traits<char>, st`
- `pxr::SdfPathExpression::SdfPathExpression(std::string const&, std::basic_string<char, std::__`
- `pxr::UsdMtlxGetUsdType(std::string const&)`
- `pxr::UsdShadeUdimUtils::ResolveUdimPath(std::string const&, pxr::TfWe`
- `pxr::UsdShadeUdimUtils::IsUdimIdentifier(std::string const&)`
- `pxr::UsdShadeUdimUtils::ReplaceUdimPattern(std::string const&, std::basic_string<char, std::_`
- `pxr::UsdShadeUdimUtils::ResolveUdimTilePaths(std::string const&, pxrInternal__aapl__pxrReserved__:`
- `pxr::Tf_PostErrorHelper(pxr::TfCallContext const&, pxr::TfDiagnosticType, std::basic_string<char, std::`
- `pxr::Tf_PostWarningHelper(pxr::TfCallContext const&, std::string cons`
- `pxr::HdDirtyBitsTranslator::RegisterTranslatorsForCustomSprimType(pxr::TfToken const&, std::function<void (pxrInternal__aapl__pxrReserved`
- `pxr::TfMakeValidIdentifier(std::string const&)`
- `pxr::ArIsPackageRelativePath(std::string const&)`
- `pxr::UsdUtilsModifyAssetPaths(pxr::TfWeakPtr<pxr::SdfLayer> const&, std::function<std::basic_string<cha`
- `pxr::ArJoinPackageRelativePath(std::string const&, std::basic_string<char, std::char_tra`
- `pxr::UsdMtlxGetPackedUsdValues(std::string const&, std::basic_string<char, std::char_tra`
- `pxr::UsdUtilsFlattenLayerStack(pxr::TfWeakPtr<pxr::UsdStage> const&, std::basic_string<char, std::char_`
- `pxr::UsdShadeMaterialBindingAPI::CanApply(pxr::UsdPrim const&, std::basic_string<char, std::char_traits<char>, std::allocator<c`
- `pxr::UsdUtilsCreateNewUsdzPackage(pxr::SdfAssetPath const&, std::basic_string<char, std::char_traits<char>, std::allocator<char`
- `pxr::ArSplitPackageRelativePathInner(std::string const&)`
- `pxr::ArSplitPackageRelativePathOuter(std::string const&)`
- `pxr::UsdUtilsExtractExternalReferences(std::string const&, std::vector<std::basic_string`
- `pxr::SdfComputeAssetPathRelativeToLayer(pxr::TfWeakPtr<pxr::SdfLayer> const&, std::basic_string<char, std::_`
- `pxr::SdfPath::IsValidIdentifier(std::string const&)`
- `pxr::TfToken::TfToken(std::string const&)`
- `pxr::TfToken::TfToken(std::string const&, pxr::TfToken::_ImmortalTag)`
- `pxr::SdfLayer::FindOrOpen(std::string const&, std::map<std::basic_string<char, std::__1:`
- `pxr::SdfLayer::SetIdentifier(std::string const&)`
- `pxr::SdfLayer::CreateAnonymous(std::string const&, std::map<std::basic_string<char, std:`
- `pxr::SdfLayer::CreateAnonymous(std::string const&, pxr::TfWeakPtr<pxr`
- `pxr::SdfLayer::OpenAsAnonymous(std::string const&, bool, std::basic_string<char, std::ch`
- `pxr::SdfLayer::SplitIdentifier(std::string const&, std::basic_string<char, std::char_tra`
- `pxr::SdfLayer::CreateIdentifier(std::string const&, std::map<std::basic_string<char, std`
- `pxr::SdfLayer::FindOrOpenRelativeToLayer(pxr::TfWeakPtr<pxr::SdfLayer> const&, std::basic_string<char, std::`
- `pxr::SdfLayer::New(pxr::TfWeakPtr<pxr::SdfFileFormat const> const&, std::basic_string<char, std::char_t`
- `pxr::SdfLayer::Find(std::string const&, std::map<std::basic_string<char, std::char_`
- `pxr::SdfLayer::Traverse(pxr::SdfPath const&, std::function<void (pxr::SdfPath const&)> const&)`
- `pxr::SdfLayer::CreateNew(pxr::TfWeakPtr<pxr::SdfFileFormat const> const&, std::basic_string<char, std::`
- `pxr::UsdStage::CreateInMemory(std::string const&, pxr::UsdStage::Init`
- `pxr::UsdStage::Open(std::string const&, pxr::UsdStage::InitialLoadSet`
- `pxr::UsdStage::CreateNew(std::string const&, pxr::UsdStage::InitialLo`
- `pxr::SdfListOp<pxr::SdfPayload>::ModifyOperations(std::function<std::optional<pxr::SdfPayload> (pxrInte`
- `pxr::SdfListOp<pxr::SdfReference>::ModifyOperations(std::function<std::optional<pxr::SdfReference> (pxr`
- `pxr::SdfListOp<pxr::SdfPath>::ModifyOperations(std::function<std::optional<pxr::SdfPath> (pxrInternal__`
- `pxr::SdfListOp<pxr::SdfPath>::ModifyOperations(std::function<std::optional<pxr::SdfPath> (pxrInternal__`
- `std::vector<std::string, std::allocator<std::basic_string<char, std::char_traits<char>, std::allocator`
- `pxr::ArResolver::CreateDefaultContextForAsset(std::string const&) const`
- `pxr::ArResolver::Resolve(std::string const&) const`
- `pxr::UsdZipFile::Find(std::string const&) const`
- `pxr::UsdProperty::SetDisplayGroup(std::string const&) const`
- `bool pxr::UsdAttribute::_Get<std::string>(std::basic_string<char, std::char_traits<char>`
- `bool pxr::UsdAttribute::_Set<std::string>(std::basic_string<char, std::char_traits<char>`
- `pxr::UsdVariantSet::HasAuthoredVariantSelection(std::string*) const`
- `pxr::UsdNamespaceEditor::CanApplyEdits(std::string*) const`
- `pxr::Tf_DiagnosticHelper::IssueFatalError(std::string const&) const`
- `pxr::SdfPath::AppendElementString(std::string const&) const`
- `pxr::TfToken::operator==(std::string const&) const`
- `pxr::UsdPrim::GetProperties(std::function<bool (pxr::TfToken const&)> const&) const`
- `pxr::UsdPrim::GetVariantSet(std::string const&) const`
- `pxr::UsdPrim::GetAuthoredProperties(std::function<bool (pxr::TfToken const&)> const&) const`
- `pxr::UsdPrim::GetAuthoredPropertyNames(std::function<bool (pxr::TfToken const&)> const&) const`
- `pxr::SdfLayer::ExportToString(std::string*) const`
- `pxr::SdfLayer::ComputeAbsolutePath(std::string const&) const`
- `pxr::SdfLayer::Export(std::string const&, std::basic_string<char, std::char_traits<char>`
- `pxr::SdfLayer::Export(std::vector<std::byte, std::allocator<std::byte>>&, std::string co`
- `pxr::UsdStage::ResolveIdentifierToEditTarget(std::string const&) const`
- `pxr::UsdObject::SetDisplayName(std::string const&) const`
- `pxr::UsdObject::SetDocumentation(std::string const&) const`

### MaterialX

- `MaterialX::ShaderNode::addInput(std::string const&, MaterialX::TypeDesc)`
- `MaterialX::ShaderNode::getInput(std::string const&)`
- `MaterialX::ShaderNode::getOutput(std::string const&)`
- `MaterialX::trimSpaces(std::string const&)`
- `MaterialX::ShaderGraph::addInputSocket(std::string const&, MaterialX::TypeDesc)`
- `MaterialX::ShaderStage::getInputBlock(std::string const&)`
- `MaterialX::ShaderStage::getOutputBlock(std::string const&)`
- `MaterialX::ShaderStage::getUniformBlock(std::string const&)`
- `MaterialX::ShaderStage::addLine(std::string const&, bool)`
- `MaterialX::splitString(std::string const&, std::basic_string<char, std::char_traits<char>, std::allocator<`
- `MaterialX::GraphElement::addMaterialNode(std::string const&, std::shared_ptr<MaterialX::Node const>)`
- `MaterialX::GraphElement::flattenSubgraphs(std::string const&, std::function<bool (std::shared_ptr<MaterialX__aa`
- `std::string const& MaterialX::getTypeString<MaterialX::Color3>()`
- `std::string const& MaterialX::getTypeString<MaterialX::Color4>()`
- `std::string const& MaterialX::getTypeString<MaterialX::Vector2>()`
- `std::string const& MaterialX::getTypeString<MaterialX::Vector3>()`
- `std::string const& MaterialX::getTypeString<MaterialX::Vector4>()`
- `std::string const& MaterialX::getTypeString<MaterialX::Matrix33>()`
- `std::string const& MaterialX::getTypeString<MaterialX::Matrix44>()`
- `std::string const& MaterialX::getTypeString<std::basic_string<char, std::char_traits<char>, std::allocator`
- `std::string const& MaterialX::getTypeString<std::vector<std::basic_string<char, std::char_traits<char>, st`
- `std::string const& MaterialX::getTypeString<std::vector<bool, std::allocator<bool>>>()`
- `std::string const& MaterialX::getTypeString<std::vector<float, std::allocator<float>>>()`
- `std::string const& MaterialX::getTypeString<std::vector<int, std::allocator<int>>>()`
- `std::string const& MaterialX::getTypeString<bool>()`
- `std::string const& MaterialX::getTypeString<float>()`
- `std::string const& MaterialX::getTypeString<int>()`
- `MaterialX::incrementName(std::string const&)`
- `std::string MaterialX::toValueString<MaterialX::Color3>(MaterialX::Color3 const&)`
- `std::string MaterialX::toValueString<MaterialX::Color4>(MaterialX::Color4 const&)`
- `std::string MaterialX::toValueString<MaterialX::Vector2>(MaterialX::Vector2 const&)`
- `std::string MaterialX::toValueString<MaterialX::Vector3>(MaterialX::Vector3 const&)`
- `std::string MaterialX::toValueString<MaterialX::Vector4>(MaterialX::Vector4 const&)`
- `std::string MaterialX::toValueString<MaterialX::Matrix33>(MaterialX::Matrix33 const&)`
- `std::string MaterialX::toValueString<MaterialX::Matrix44>(MaterialX::Matrix44 const&)`
- `std::string MaterialX::toValueString<std::string`
- `std::string MaterialX::toValueString<std::vector<std::basic_string<char, std::char_traits<char>, std::__1:`
- `std::string MaterialX::toValueString<std::vector<bool, std::allocator<bool>>>(std::vector<bool, std::`
- `std::string MaterialX::toValueString<std::vector<float, std::allocator<float>>>(std::vector<float, std::__`
- `std::string MaterialX::toValueString<std::vector<int, std::allocator<int>>>(std::vector<int, std::all`
- `std::string MaterialX::toValueString<bool>(bool const&)`
- `std::string MaterialX::toValueString<float>(float const&)`
- `std::string MaterialX::toValueString<int>(int const&)`
- `MaterialX::getShaderNodes(std::shared_ptr<MaterialX::Node>, std::string const&, std::basic_string<char, s`
- `MaterialX::ShaderGenerator::registerImplementation(std::vector<std::string, std::allocator<std::basic_stri`
- `MaterialX::createValidName(std::string, char)`
- `bool MaterialX::fromValueString<bool>(std::string const&)`
- `MaterialX::getNodeDefInput(std::shared_ptr<MaterialX::Input>, std::string const&)`
- `MaterialX::InterfaceElement::setConnectedOutput(std::string const&, std::shared_ptr<MaterialX::Output>)`
- `MaterialX::ScalarTypeSyntax::ScalarTypeSyntax(MaterialX::Syntax const*, std::string const&, std::basic_string<`
- `MaterialX::ScalarTypeSyntax::ScalarTypeSyntax(MaterialX::Syntax const*, std::string const&, std::basic_string<`
- `MaterialX::StringTypeSyntax::StringTypeSyntax(MaterialX::Syntax const*, std::string const&, std::basic_string<`
- `MaterialX::getEnvironmentPath(std::string const&)`
- `MaterialX::AggregateTypeSyntax::AggregateTypeSyntax(MaterialX::Syntax const*, std::string const&, std::basic_s`
- `MaterialX::AggregateTypeSyntax::AggregateTypeSyntax(MaterialX::Syntax const*, std::string const&, std::basic_s`
- `MaterialX::DefaultColorManagementSystem::DefaultColorManagementSystem(std::string const&)`
- `MaterialX::Node::setConnectedNode(std::string const&, std::shared_ptr<MaterialX::Node const>)`
- `MaterialX::Node::addInputFromNodeDef(std::string const&)`
- `MaterialX::Value::createValueFromStrings(std::string const&, std::basic_string<char, std::char_traits<char>, st`
- `MaterialX::Shader::getStage(std::string const&)`
- `MaterialX::Syntax::registerInvalidTokens(std::unordered_map<std::string, std::basic_string<char, std::char`
- `MaterialX::Syntax::registerReservedWords(std::set<std::string, std::less<std::basic_string<char, std::__1:`
- `MaterialX::Element::setAttribute(std::string const&, std::basic_string<char, std::char_traits<char>, std::`
- `MaterialX::Element::removeAttribute(std::string const&)`
- `MaterialX::FilePath::assign(std::string const&)`
- `MaterialX::ShaderNode::getInput(std::string const&) const`
- `MaterialX::TypeSystem::getType(std::string const&) const`
- `MaterialX::StringResolver::resolve(std::string const&, std::basic_string<char, std::char_traits<char>, std::__1`
- `MaterialX::ShaderGenerator::emitString(std::string const&, MaterialX::ShaderStage&) const`
- `MaterialX::ShaderGenerator::createStage(std::string const&, MaterialX::Shader&) const`
- `MaterialX::ShaderGenerator::emitComment(std::string const&, MaterialX::ShaderStage&) const`
- `MaterialX::ShaderGenerator::replaceTokens(std::unordered_map<std::string, std::basic_string<char, std::cha`
- `MaterialX::ShaderGenerator::emitVariableDeclaration(MaterialX::ShaderPort const*, std::string const&, MaterialX__aa`
- `MaterialX::ShaderGenerator::emitVariableDeclarations(MaterialX::VariableBlock const&, std::string const&, std::__1:`
- `MaterialX::ShaderGenerator::emitLine(std::string const&, MaterialX::ShaderStage&, bool) const`
- `MaterialX::ShaderGenerator::emitBlock(std::string const&, MaterialX::FilePath const&, MaterialX::GenContext&,`
- `MaterialX::InterfaceElement::getActiveInput(std::string const&) const`
- `MaterialX::InterfaceElement::getDeclaration(std::string const&) const`
- `MaterialX::InterfaceElement::getActiveOutput(std::string const&) const`
- `MaterialX::OslShaderGenerator::createShader(std::string const&, std::shared_ptr<MaterialX::Element>, MaterialX`
- `MaterialX::OslShaderGenerator::generate(std::string const&, std::shared_ptr<MaterialX::Element>, MaterialX__aa`
- `MaterialX::Node::getNodeDef(std::string const&, bool) const`
- `std::string const& MaterialX::Value::asA<std::basic_string<char, std::char_traits<char>, std::allocator<ch`
- `bool MaterialX::Value::isA<std::string>() const`
- `bool MaterialX::Value::isA<std::vector<std::string, std::allocator<std::basic_string<char, std::char_`
- `MaterialX::Shader::getStage(std::string const&) const`
- `MaterialX::Syntax::makeValidName(std::string&) const`
- `MaterialX::Syntax::makeIdentifier(std::string&, std::unordered_map<std::basic_string<char, std::char_trait`
- `MaterialX::Syntax::getVariableName(std::string const&, MaterialX::TypeDesc, std::unordered_map<std::basic`
- `MaterialX::Syntax::createStructSyntax(std::string const&, std::basic_string<char, std::char_traits<char>, std::`
- `MaterialX::Element::getDescendant(std::string const&) const`
- `std::shared_ptr<MaterialX::GeomPropDef> MaterialX::Element::getChildOfType<MaterialX::GeomPropDef>(std::basic_string<char, std::char_traits<char>, std::allocator<`
- `std::shared_ptr<MaterialX::Input> MaterialX::Element::getChildOfType<MaterialX::Input>(std::string const`
- `std::shared_ptr<MaterialX::Output> MaterialX::Element::getChildOfType<MaterialX::Output>(std::string con`
- `std::shared_ptr<MaterialX::NodeDef> MaterialX::Element::getChildOfType<MaterialX::NodeDef>(std::string c`
- `std::vector<std::shared_ptr<MaterialX::Node>, std::allocator<std::shared_ptr<MaterialX::Node>>> MaterialX::Element::getChildrenOfType<MaterialX::Node>(std::`
- `std::vector<std::shared_ptr<MaterialX::Input>, std::allocator<std::shared_ptr<MaterialX::Input>>> MaterialX::Element::getChildrenOfType<MaterialX::Input>(st`
- `std::vector<std::shared_ptr<MaterialX::NodeDef>, std::allocator<std::shared_ptr<MaterialX::NodeDef>>> MaterialX::Element::getChildrenOfType<MaterialX::NodeD`
- `MaterialX::Element::isAttributeEquivalent(std::shared_ptr<MaterialX::Element const>, std::string const&, Mater`
- `MaterialX::Element::getChild(std::string const&) const`
- `MaterialX::Element::validate(std::string*) const`
- `MaterialX::NodeDef::getImplementation(std::string const&, bool) const`
- `MaterialX::Document::getMatchingNodeDefs(std::string const&) const`
- `MaterialX::FilePath::getFilesInDirectory(std::string const&) const`

### OpenVDB

- `openvdb::v12_1aapl::io::GridDescriptor::nameAsString(std::string const&)`
- `openvdb::v12_1aapl::io::File::readGridMetadata(std::string const&)`
- `openvdb::v12_1aapl::io::File::File(std::string const&)`
- `openvdb::v12_1aapl::math::MapRegistry::isRegistered(std::string const&)`
- `openvdb::v12_1aapl::math::MapRegistry::createMap(std::string const&)`
- `openvdb::v12_1aapl::util::printBytes(std::basic_ostream<char, std::char_traits<char>>&, unsigned long long, std::basic_string<char, std::char_traits<char>, std::allocator<char`
- `openvdb::v12_1aapl::MetaMap::insertMeta(std::string const&, openvdb::v12_1aapl::Metadata const&)`
- `openvdb::v12_1aapl::MetaMap::removeMeta(std::string const&)`
- `openvdb::v12_1aapl::GridBase::setName(std::string const&)`
- `openvdb::v12_1aapl::Metadata::createMetadata(std::string const&)`
- `openvdb::v12_1aapl::Metadata::isRegisteredType(std::string const&)`
- `openvdb::v12_1aapl::math::Transform::print(std::basic_ostream<char, std::char_traits<char>>&, std::string const&) con`

