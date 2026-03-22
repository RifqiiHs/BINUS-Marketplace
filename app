import React, { useState, useEffect, useMemo } from 'react';
import { 
  Search, 
  ShoppingCart, 
  MessageCircle, 
  User, 
  Plus, 
  Star, 
  ArrowLeft, 
  Filter, 
  CheckCircle, 
  ShieldCheck, 
  LogOut,
  Image as ImageIcon,
  Send,
  MoreVertical,
  Clock,
  ChevronRight,
  AlertCircle
} from 'lucide-react';

// --- Models (Based on Class Diagram) ---
// User: userID, name, email, nim, verifiedStatus, rating
// Product: productID, name, description, price, category, location, status (Approved/Pending)
// Transaction: transactionID, finalPrice, paymentMethod, deliveryMethod, meetingLocation, status
// Review: reviewID, rating, comment, reviewDate
// Chat: chatID, senderID, message, timestamp

const CATEGORIES = ["Semua", "Buku", "Elektronik", "Fashion", "Jasa", "Lainnya"];

const App = () => {
  const [currentPage, setCurrentPage] = useState('login');
  const [user, setUser] = useState(null);
  const [products, setProducts] = useState([
    { id: 1, name: "Buku Algoritma & Struktur Data", price: 150000, category: "Buku", sellerId: "U002", sellerName: "Budi", location: "Anggrek Campus", description: "Kondisi 95% mulus, jarang dipakai.", status: "Approved", rating: 4.5 },
    { id: 2, name: "Kabel HDMI 2m", price: 50000, category: "Elektronik", sellerId: "U003", sellerName: "Siti", location: "Syahdan Campus", description: "Bisa untuk presentasi di kelas.", status: "Approved", rating: 4.8 },
    { id: 3, name: "Jasa Joki Matkul Kalkulus", price: 200000, category: "Jasa", sellerId: "U002", sellerName: "Budi", location: "Online", description: "Bimbingan materi sampai paham.", status: "Pending", rating: 0 },
  ]);
  const [transactions, setTransactions] = useState([]);
  const [chats, setChats] = useState([]);
  const [selectedProduct, setSelectedProduct] = useState(null);
  const [searchQuery, setSearchQuery] = useState("");
  const [filterCategory, setFilterCategory] = useState("Semua");

  // --- Auth Logic (UC-001) ---
  const handleLogin = (e) => {
    e.preventDefault();
    const email = e.target.email.value;
    const nim = e.target.nim.value;

    // Simulation of BINUS SSO Verification (Activity Diagram)
    if (email.endsWith("@binus.ac.id") || email.endsWith("@binus.edu")) {
      const isAdmin = email.includes("admin");
      setUser({
        id: isAdmin ? "ADMIN01" : "U001",
        name: isAdmin ? "System Admin" : "Andi Binusian",
        email: email,
        nim: nim,
        verifiedStatus: "Verified",
        role: isAdmin ? "Admin" : "Student",
        rating: 4.9
      });
      setCurrentPage('home');
    } else {
      alert("Gunakan Email Institusi BINUS yang Valid!");
    }
  };

  // --- Navigation Logic ---
  const renderPage = () => {
    switch(currentPage) {
      case 'login': return <LoginPage onLogin={handleLogin} />;
      case 'home': return <HomePage user={user} products={products} onSelect={viewProduct} searchQuery={searchQuery} setSearchQuery={setSearchQuery} filterCategory={filterCategory} setFilterCategory={setFilterCategory} />;
      case 'product-detail': return <ProductDetailPage product={selectedProduct} user={user} onStartChat={startChat} onBack={() => setCurrentPage('home')} />;
      case 'chat': return <ChatPage product={selectedProduct} user={user} onBack={() => setCurrentPage('product-detail')} onCreateTransaction={createTransaction} />;
      case 'transactions': return <TransactionPage transactions={transactions} user={user} onComplete={completeTransaction} onBack={() => setCurrentPage('home')} />;
      case 'profile': return <ProfilePage user={user} products={products} onLogout={() => {setUser(null); setCurrentPage('login');}} onBack={() => setCurrentPage('home')} />;
      case 'admin-mod': return <AdminModerationPage products={products} setProducts={setProducts} onBack={() => setCurrentPage('profile')} />;
      case 'add-product': return <AddProductPage user={user} onAdd={(p) => {setProducts([...products, p]); setCurrentPage('home');}} onBack={() => setCurrentPage('home')} />;
      default: return <HomePage user={user} products={products} />;
    }
  };

  const viewProduct = (p) => {
    setSelectedProduct(p);
    setCurrentPage('product-detail');
  };

  const startChat = (p) => {
    setSelectedProduct(p);
    setCurrentPage('chat');
  };

  const createTransaction = (p, agreement) => {
    const newTx = {
      id: Date.now(),
      productId: p.id,
      productName: p.name,
      sellerId: p.sellerId,
      buyerId: user.id,
      price: p.price,
      status: 'Pending Payment',
      agreement: agreement,
      timestamp: new Date().toLocaleString(),
      reviewSubmitted: false
    };
    setTransactions([...transactions, newTx]);
    setCurrentPage('transactions');
  };

  const completeTransaction = (txId) => {
    setTransactions(transactions.map(tx => 
      tx.id === txId ? { ...tx, status: 'Completed' } : tx
    ));
  };

  return (
    <div className="flex flex-col h-screen max-w-md mx-auto bg-gray-50 border-x overflow-hidden shadow-2xl font-sans">
      <div className="flex-1 overflow-y-auto pb-20">
        {renderPage()}
      </div>
      
      {/* Bottom Navigation (except for login) */}
      {user && currentPage !== 'login' && (
        <div className="fixed bottom-0 w-full max-w-md bg-white border-t flex justify-around py-3 px-2 z-50">
          <NavBtn icon={<ShoppingCart />} label="Pasar" active={currentPage === 'home'} onClick={() => setCurrentPage('home')} />
          <NavBtn icon={<MessageCircle />} label="Pesan" active={currentPage === 'chat_list'} onClick={() => {}} />
          <NavBtn icon={<Plus className="bg-orange-500 text-white rounded-full p-1" size={28}/>} label="Jual" active={currentPage === 'add-product'} onClick={() => setCurrentPage('add-product')} />
          <NavBtn icon={<Clock />} label="Transaksi" active={currentPage === 'transactions'} onClick={() => setCurrentPage('transactions')} />
          <NavBtn icon={<User />} label="Profil" active={currentPage === 'profile'} onClick={() => setCurrentPage('profile')} />
        </div>
      )}
    </div>
  );
};

const NavBtn = ({ icon, label, active, onClick }) => (
  <button onClick={onClick} className={`flex flex-col items-center transition-colors ${active ? 'text-orange-500 font-bold' : 'text-gray-400'}`}>
    {icon}
    <span className="text-[10px] mt-1 uppercase tracking-tighter">{label}</span>
  </button>
);

// --- Pages ---

const LoginPage = ({ onLogin }) => (
  <div className="flex flex-col items-center justify-center h-full px-8 bg-white">
    <div className="mb-10 text-center">
      <div className="bg-orange-500 text-white p-4 rounded-3xl inline-block mb-4 shadow-lg">
        <ShoppingCart size={48} />
      </div>
      <h1 className="text-2xl font-black text-gray-800 tracking-tight">BINUS Marketplace</h1>
      <p className="text-gray-500 text-sm">Khusus Mahasiswa BINUS University</p>
    </div>
    
    <form onSubmit={onLogin} className="w-full space-y-4">
      <div className="space-y-1">
        <label className="text-xs font-bold text-gray-400 ml-1 uppercase">Email BINUS</label>
        <input name="email" type="email" placeholder="example@binus.ac.id" required className="w-full p-4 bg-gray-100 rounded-2xl border-none focus:ring-2 focus:ring-orange-400 transition-all outline-none" />
      </div>
      <div className="space-y-1">
        <label className="text-xs font-bold text-gray-400 ml-1 uppercase">NIM / Password</label>
        <input name="nim" type="password" placeholder="••••••••" required className="w-full p-4 bg-gray-100 rounded-2xl border-none focus:ring-2 focus:ring-orange-400 transition-all outline-none" />
      </div>
      <button type="submit" className="w-full bg-orange-500 text-white font-bold py-4 rounded-2xl shadow-lg hover:bg-orange-600 active:scale-95 transition-all mt-4">
        Masuk dengan SSO
      </button>
    </form>
    
    <div className="mt-8 flex items-center gap-2 text-gray-400 text-xs uppercase tracking-widest font-bold">
      <ShieldCheck size={16} /> Secured by SSO Campus
    </div>
  </div>
);

const HomePage = ({ user, products, onSelect, searchQuery, setSearchQuery, filterCategory, setFilterCategory }) => {
  const filteredProducts = products.filter(p => 
    p.status === "Approved" && 
    p.name.toLowerCase().includes(searchQuery.toLowerCase()) && 
    (filterCategory === "Semua" || p.category === filterCategory)
  );

  return (
    <div className="p-4 space-y-6">
      <div className="flex justify-between items-center">
        <div>
          <h2 className="text-xl font-black text-gray-800">Halo, {user.name.split(' ')[0]}!</h2>
          <p className="text-xs text-gray-400 flex items-center gap-1 font-semibold uppercase tracking-wide">
            <CheckCircle size={12} className="text-green-500" /> {user.verifiedStatus} Mahasiswa
          </p>
        </div>
        <div className="relative">
          <ShoppingCart className="text-gray-400" />
          <div className="absolute -top-1 -right-1 bg-red-500 w-3 h-3 rounded-full border-2 border-white"></div>
        </div>
      </div>

      {/* Search Bar (UC-002) */}
      <div className="relative group">
        <Search className="absolute left-4 top-1/2 -translate-y-1/2 text-gray-400 group-focus-within:text-orange-500 transition-colors" size={20} />
        <input 
          value={searchQuery}
          onChange={(e) => setSearchQuery(e.target.value)}
          className="w-full pl-12 pr-4 py-4 bg-white rounded-2xl shadow-sm border border-gray-100 focus:ring-2 focus:ring-orange-100 transition-all outline-none" 
          placeholder="Cari buku, elektronik, jasa..." 
        />
      </div>

      {/* Categories */}
      <div className="flex gap-2 overflow-x-auto pb-2 scrollbar-hide no-scrollbar">
        {CATEGORIES.map(cat => (
          <button 
            key={cat} 
            onClick={() => setFilterCategory(cat)}
            className={`px-6 py-2 rounded-full whitespace-nowrap text-sm font-bold transition-all ${filterCategory === cat ? 'bg-orange-500 text-white shadow-md' : 'bg-white text-gray-400 border border-gray-100 hover:border-orange-200'}`}
          >
            {cat}
          </button>
        ))}
      </div>

      {/* Product List */}
      <div className="grid grid-cols-2 gap-4">
        {filteredProducts.length > 0 ? filteredProducts.map(product => (
          <div 
            key={product.id} 
            onClick={() => onSelect(product)}
            className="bg-white rounded-2xl overflow-hidden shadow-sm border border-gray-50 active:scale-95 transition-transform"
          >
            <div className="h-32 bg-gray-100 flex items-center justify-center text-gray-300 relative">
              <ImageIcon size={32} />
              <div className="absolute top-2 right-2 bg-white/80 backdrop-blur px-2 py-1 rounded-lg text-[10px] font-bold text-orange-600">
                {product.category}
              </div>
            </div>
            <div className="p-3 space-y-1">
              <h3 className="font-bold text-sm text-gray-800 line-clamp-1">{product.name}</h3>
              <p className="text-orange-500 font-black text-sm">Rp {product.price.toLocaleString()}</p>
              <div className="flex items-center justify-between mt-2 pt-2 border-t border-gray-50">
                <span className="text-[10px] text-gray-400 font-medium truncate w-20">{product.location}</span>
                <div className="flex items-center gap-0.5 text-yellow-500">
                  <Star size={10} fill="currentColor" />
                  <span className="text-[10px] font-bold">{product.rating || 'New'}</span>
                </div>
              </div>
            </div>
          </div>
        )) : (
          <div className="col-span-2 py-20 text-center text-gray-400 font-medium">
            Tidak ada produk ditemukan.
          </div>
        )}
      </div>
    </div>
  );
};

const ProductDetailPage = ({ product, onBack, onStartChat }) => (
  <div className="bg-white min-h-full pb-10">
    <div className="relative h-72 bg-gray-100 flex items-center justify-center">
      <button onClick={onBack} className="absolute top-6 left-6 p-2 bg-white/90 backdrop-blur rounded-xl shadow-md z-10">
        <ArrowLeft size={20} />
      </button>
      <ImageIcon size={64} className="text-gray-300" />
    </div>

    <div className="px-6 -mt-6 bg-white rounded-t-[32px] pt-8 space-y-6">
      <div className="flex justify-between items-start">
        <div className="space-y-1">
          <span className="bg-orange-100 text-orange-600 px-3 py-1 rounded-full text-[10px] font-black uppercase">{product.category}</span>
          <h2 className="text-2xl font-black text-gray-800 leading-tight">{product.name}</h2>
          <p className="text-2xl text-orange-500 font-black">Rp {product.price.toLocaleString()}</p>
        </div>
        <button className="p-3 bg-gray-50 rounded-2xl text-gray-400">
          <Filter size={20} />
        </button>
      </div>

      <div className="p-4 bg-orange-50 rounded-2xl flex items-center gap-4">
        <div className="w-12 h-12 bg-orange-200 rounded-xl flex items-center justify-center font-bold text-orange-700">
          {product.sellerName[0]}
        </div>
        <div className="flex-1">
          <h4 className="font-bold text-gray-800 text-sm">{product.sellerName}</h4>
          <p className="text-[10px] text-gray-500 uppercase tracking-widest font-bold">BINUS Student Seller</p>
        </div>
        <div className="flex items-center gap-1 text-orange-500">
          <Star size={14} fill="currentColor" />
          <span className="font-bold text-sm">4.8</span>
        </div>
      </div>

      <div className="space-y-2">
        <h4 className="font-black text-gray-800 text-sm uppercase tracking-wide">Deskripsi</h4>
        <p className="text-gray-500 text-sm leading-relaxed">{product.description}</p>
      </div>

      <div className="pt-4 grid grid-cols-2 gap-4">
        <button onClick={() => onStartChat(product)} className="flex items-center justify-center gap-2 bg-gray-100 text-gray-600 py-4 rounded-2xl font-bold active:scale-95 transition-all">
          <MessageCircle size={20} /> Chat Seller
        </button>
        <button onClick={() => onStartChat(product)} className="flex items-center justify-center gap-2 bg-orange-500 text-white py-4 rounded-2xl font-bold shadow-lg shadow-orange-100 active:scale-95 transition-all">
          Beli Sekarang
        </button>
      </div>
    </div>
  </div>
);

const ChatPage = ({ product, user, onBack, onCreateTransaction }) => {
  const [messages, setMessages] = useState([
    { id: 1, sender: 'system', text: `Menghubungi ${product.sellerName} terkait ${product.name}`, time: '12:00' }
  ]);
  const [inputText, setInputText] = useState("");

  const sendMessage = () => {
    if (!inputText.trim()) return;
    setMessages([...messages, { id: Date.now(), sender: 'me', text: inputText, time: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) }]);
    setInputText("");
    
    // Auto-reply simulation (Activity Diagram - Negotiate)
    setTimeout(() => {
      setMessages(prev => [...prev, { id: Date.now() + 1, sender: 'seller', text: "Halo Binusian! Barangnya masih ready kok. Mau COD atau gimana?", time: '12:01' }]);
    }, 1000);
  };

  return (
    <div className="flex flex-col h-full bg-white">
      {/* Header */}
      <div className="p-4 border-b flex items-center gap-4 bg-white sticky top-0 z-20">
        <button onClick={onBack}><ArrowLeft size={20} /></button>
        <div className="flex-1 flex items-center gap-3">
          <div className="w-10 h-10 bg-gray-100 rounded-full flex items-center justify-center text-xs font-bold">{product.sellerName[0]}</div>
          <div>
            <h4 className="font-bold text-sm leading-none">{product.sellerName}</h4>
            <span className="text-[10px] text-green-500 font-bold">Online</span>
          </div>
        </div>
        <button onClick={() => onCreateTransaction(product, "Nego Selesai - COD @ Kampus")} className="bg-orange-500 text-white text-[10px] font-black px-3 py-2 rounded-lg uppercase tracking-wider">
          Buat Kesepakatan
        </button>
      </div>

      {/* Product Context */}
      <div className="p-3 bg-gray-50 border-b flex items-center gap-3">
        <div className="w-12 h-12 bg-white border rounded-lg flex items-center justify-center text-gray-300"><ImageIcon size={16} /></div>
        <div className="flex-1">
          <p className="text-[10px] font-bold text-gray-400 uppercase leading-none">Menanyakan tentang</p>
          <h5 className="text-xs font-bold text-gray-800 mt-1">{product.name}</h5>
        </div>
        <p className="font-black text-orange-500 text-xs text-right">Rp {product.price.toLocaleString()}</p>
      </div>

      {/* Messages */}
      <div className="flex-1 p-4 overflow-y-auto space-y-4 flex flex-col no-scrollbar">
        {messages.map(m => (
          <div key={m.id} className={`max-w-[80%] p-3 rounded-2xl text-sm ${
            m.sender === 'me' ? 'bg-orange-500 text-white self-end rounded-tr-none' : 
            m.sender === 'system' ? 'bg-gray-100 text-gray-500 self-center text-xs' : 
            'bg-gray-100 text-gray-800 self-start rounded-tl-none'
          }`}>
            {m.text}
            <div className={`text-[8px] mt-1 ${m.sender === 'me' ? 'text-orange-100' : 'text-gray-400'} font-bold`}>{m.time}</div>
          </div>
        ))}
      </div>

      {/* Input */}
      <div className="p-4 border-t flex items-center gap-3 bg-white">
        <button className="text-gray-400"><Plus size={24} /></button>
        <input 
          value={inputText}
          onChange={(e) => setInputText(e.target.value)}
          onKeyPress={(e) => e.key === 'Enter' && sendMessage()}
          placeholder="Ketik pesan..." 
          className="flex-1 bg-gray-100 p-3 rounded-2xl outline-none text-sm" 
        />
        <button onClick={sendMessage} className="p-3 bg-orange-500 text-white rounded-full"><Send size={18} /></button>
      </div>
    </div>
  );
};

const TransactionPage = ({ transactions, onComplete }) => {
  const [showReview, setShowReview] = useState(null);

  return (
    <div className="p-4 space-y-6">
      <h2 className="text-2xl font-black text-gray-800">Transaksi Saya</h2>
      
      {transactions.length === 0 ? (
        <div className="py-20 text-center space-y-4">
          <div className="bg-gray-100 w-20 h-20 rounded-full mx-auto flex items-center justify-center text-gray-300">
            <ShoppingCart size={32} />
          </div>
          <p className="text-gray-400 font-medium">Belum ada transaksi.</p>
        </div>
      ) : (
        <div className="space-y-4">
          {transactions.map(tx => (
            <div key={tx.id} className="bg-white p-5 rounded-3xl shadow-sm border border-gray-100 space-y-4">
              <div className="flex justify-between items-start">
                <div className="space-y-1">
                  <span className={`text-[10px] font-black uppercase px-2 py-1 rounded-lg ${tx.status === 'Completed' ? 'bg-green-100 text-green-600' : 'bg-blue-100 text-blue-600'}`}>
                    {tx.status}
                  </span>
                  <h4 className="font-bold text-gray-800">{tx.productName}</h4>
                  <p className="text-xs text-gray-400">{tx.timestamp}</p>
                </div>
                <p className="font-black text-orange-500">Rp {tx.price.toLocaleString()}</p>
              </div>
              
              <div className="bg-gray-50 p-3 rounded-2xl text-[10px] font-bold text-gray-500 uppercase flex items-center gap-2">
                <ShieldCheck size={14} className="text-orange-500" /> Kesepakatan: {tx.agreement}
              </div>

              {tx.status === 'Pending Payment' && (
                <div className="space-y-3">
                  <div className="p-4 border-2 border-dashed border-gray-200 rounded-2xl flex flex-col items-center justify-center gap-2 text-gray-400">
                    <ImageIcon size={24} />
                    <span className="text-[10px] font-bold uppercase">Upload Bukti Bayar</span>
                  </div>
                  <button onClick={() => onComplete(tx.id)} className="w-full bg-orange-500 text-white py-3 rounded-2xl font-bold text-sm shadow-md">
                    Konfirmasi Pembayaran
                  </button>
                </div>
              )}

              {tx.status === 'Completed' && !tx.reviewSubmitted && (
                <button onClick={() => setShowReview(tx)} className="w-full border border-orange-200 text-orange-600 py-3 rounded-2xl font-bold text-sm hover:bg-orange-50 transition-all">
                  Beri Rating & Review
                </button>
              )}

              {tx.status === 'Completed' && tx.reviewSubmitted && (
                <div className="flex items-center gap-2 text-green-500 text-xs font-bold py-2">
                  <CheckCircle size={14} /> Review Telah Dikirim
                </div>
              )}
            </div>
          ))}
        </div>
      )}

      {/* Review Modal (UC-005) */}
      {showReview && (
        <div className="fixed inset-0 bg-black/60 backdrop-blur-sm z-[100] flex items-end animate-in fade-in slide-in-from-bottom duration-300">
          <div className="bg-white w-full max-w-md mx-auto rounded-t-[40px] p-8 space-y-6">
            <div className="text-center space-y-2">
              <h3 className="text-xl font-black text-gray-800">Bagaimana Barangnya?</h3>
              <p className="text-sm text-gray-400">Beri ulasan untuk membantu Binusian lain</p>
            </div>
            
            <div className="flex justify-center gap-4 py-4">
              {[1,2,3,4,5].map(i => <Star key={i} size={32} className="text-yellow-400 hover:fill-current cursor-pointer transition-all" />)}
            </div>

            <textarea placeholder="Ceritakan pengalaman transaksimu..." className="w-full bg-gray-100 p-4 rounded-3xl outline-none text-sm h-32"></textarea>
            
            <div className="flex gap-4">
              <button onClick={() => setShowReview(null)} className="flex-1 py-4 text-gray-400 font-bold">Batal</button>
              <button onClick={() => {
                const updated = transactions.map(t => t.id === showReview.id ? {...t, reviewSubmitted: true} : t);
                // In a real app we'd call a state update function passed as prop
                setShowReview(null);
                alert("Review berhasil dikirim! Seller mendapatkan rating tambahan.");
              }} className="flex-[2] bg-orange-500 text-white py-4 rounded-2xl font-bold shadow-lg shadow-orange-100">Kirim Review</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

const ProfilePage = ({ user, products, onLogout, onBack }) => {
  const userProducts = products.filter(p => p.sellerId === user.id);
  const pendingMod = products.filter(p => p.status === 'Pending').length;

  return (
    <div className="p-6 space-y-8">
      <div className="flex flex-col items-center text-center space-y-4">
        <div className="w-24 h-24 bg-orange-100 rounded-[32px] flex items-center justify-center text-3xl font-black text-orange-600 shadow-inner relative">
          {user.name[0]}
          <div className="absolute -bottom-1 -right-1 bg-green-500 p-1.5 rounded-xl border-4 border-white">
            <CheckCircle size={14} className="text-white" />
          </div>
        </div>
        <div>
          <h2 className="text-2xl font-black text-gray-800 leading-tight">{user.name}</h2>
          <p className="text-sm text-gray-400 font-medium">NIM: {user.nim}</p>
        </div>
      </div>

      <div className="grid grid-cols-2 gap-4">
        <div className="bg-white p-4 rounded-3xl border border-gray-100 text-center space-y-1">
          <p className="text-[10px] font-black text-gray-400 uppercase tracking-widest">Rating Mahasiswa</p>
          <div className="flex items-center justify-center gap-1 text-orange-500 font-black text-xl">
            <Star size={18} fill="currentColor" /> {user.rating}
          </div>
        </div>
        <div className="bg-white p-4 rounded-3xl border border-gray-100 text-center space-y-1">
          <p className="text-[10px] font-black text-gray-400 uppercase tracking-widest">Barang Dijual</p>
          <div className="text-gray-800 font-black text-xl">{userProducts.length}</div>
        </div>
      </div>

      <div className="space-y-3">
        <h4 className="text-xs font-black text-gray-400 uppercase tracking-[2px] ml-1">Menu Utama</h4>
        <div className="bg-white rounded-[32px] border border-gray-50 overflow-hidden shadow-sm">
          <MenuLink icon={<ShoppingCart size={18}/>} title="Daftar Jualanku" />
          <MenuLink icon={<MessageCircle size={18}/>} title="Pusat Bantuan" />
          <MenuLink icon={<ShieldCheck size={18}/>} title="Keamanan Akun" />
          {user.role === 'Admin' && (
             <div onClick={() => {}} className="p-4 border-b flex items-center justify-between bg-orange-50">
               <div className="flex items-center gap-4 text-orange-600">
                 <ShieldCheck size={18} />
                 <span className="font-bold text-sm">Moderasi Produk</span>
               </div>
               <div className="bg-orange-600 text-white text-[10px] px-2 py-0.5 rounded-full">{pendingMod}</div>
             </div>
          )}
        </div>
      </div>

      <button onClick={onLogout} className="w-full flex items-center justify-center gap-2 text-red-500 font-bold py-4 hover:bg-red-50 rounded-2xl transition-all">
        <LogOut size={20} /> Keluar Akun
      </button>
    </div>
  );
};

const MenuLink = ({ icon, title, count }) => (
  <div className="p-4 border-b last:border-none flex items-center justify-between hover:bg-gray-50 cursor-pointer">
    <div className="flex items-center gap-4 text-gray-600">
      {icon}
      <span className="font-bold text-sm">{title}</span>
    </div>
    {count ? <div className="bg-orange-500 text-white text-[10px] px-2 py-0.5 rounded-full">{count}</div> : <ChevronRight size={16} className="text-gray-300" />}
  </div>
);

const AddProductPage = ({ onAdd, onBack, user }) => {
  const handleSubmit = (e) => {
    e.preventDefault();
    const newProduct = {
      id: Date.now(),
      name: e.target.pname.value,
      price: parseInt(e.target.pprice.value),
      category: e.target.pcat.value,
      description: e.target.pdesc.value,
      sellerId: user.id,
      sellerName: user.name,
      location: "Binus Campus",
      status: "Pending", // Needs Admin Moderation (UC-006)
      rating: 0
    };
    onAdd(newProduct);
    alert("Produk berhasil diajukan! Menunggu moderasi admin.");
  };

  return (
    <div className="p-6 bg-white min-h-full">
      <div className="flex items-center gap-4 mb-8">
        <button onClick={onBack}><ArrowLeft /></button>
        <h2 className="text-xl font-black text-gray-800">Jual Barang Baru</h2>
      </div>

      <form onSubmit={handleSubmit} className="space-y-6">
        <div className="w-full h-48 bg-gray-100 rounded-3xl flex flex-col items-center justify-center gap-2 text-gray-400 border-2 border-dashed">
          <ImageIcon size={32} />
          <span className="text-xs font-bold uppercase">Tambah Foto Produk</span>
        </div>

        <div className="space-y-4">
          <Input label="Nama Produk" name="pname" placeholder="Contoh: Buku Statistik semester 2" />
          <div className="grid grid-cols-2 gap-4">
            <Input label="Harga (Rp)" name="pprice" type="number" placeholder="50000" />
            <div className="space-y-1">
              <label className="text-[10px] font-black text-gray-400 uppercase tracking-widest ml-1">Kategori</label>
              <select name="pcat" className="w-full p-4 bg-gray-100 rounded-2xl outline-none font-bold text-sm border-none appearance-none">
                {CATEGORIES.slice(1).map(c => <option key={c} value={c}>{c}</option>)}
              </select>
            </div>
          </div>
          <div className="space-y-1">
            <label className="text-[10px] font-black text-gray-400 uppercase tracking-widest ml-1">Deskripsi</label>
            <textarea name="pdesc" className="w-full p-4 bg-gray-100 rounded-2xl outline-none text-sm min-h-[100px]" placeholder="Jelaskan kondisi barang..."></textarea>
          </div>
        </div>

        <button type="submit" className="w-full bg-orange-500 text-white py-4 rounded-2xl font-black shadow-lg shadow-orange-100">
          Ajukan Moderasi
        </button>
      </form>
    </div>
  );
};

const Input = ({ label, ...props }) => (
  <div className="space-y-1">
    <label className="text-[10px] font-black text-gray-400 uppercase tracking-widest ml-1">{label}</label>
    <input className="w-full p-4 bg-gray-100 rounded-2xl outline-none font-bold text-sm border-none focus:ring-2 focus:ring-orange-100 transition-all" {...props} />
  </div>
);

const AdminModerationPage = ({ products, setProducts, onBack }) => {
  const pendingItems = products.filter(p => p.status === 'Pending');

  const updateStatus = (id, status) => {
    setProducts(products.map(p => p.id === id ? {...p, status} : p));
  };

  return (
    <div className="p-6">
      <div className="flex items-center gap-4 mb-8">
        <button onClick={onBack}><ArrowLeft /></button>
        <h2 className="text-xl font-black text-gray-800">Moderasi Produk</h2>
      </div>

      {pendingItems.length === 0 ? (
        <div className="text-center py-20 text-gray-400 font-medium">Antrian moderasi kosong.</div>
      ) : (
        <div className="space-y-4">
          {pendingItems.map(p => (
            <div key={p.id} className="bg-white p-5 rounded-3xl border border-gray-100 space-y-4">
              <div className="flex gap-4">
                <div className="w-16 h-16 bg-gray-100 rounded-2xl flex items-center justify-center text-gray-300"><ImageIcon size={20} /></div>
                <div className="flex-1">
                  <h4 className="font-bold text-gray-800 leading-tight">{p.name}</h4>
                  <p className="text-xs text-orange-500 font-bold mt-1">Rp {p.price.toLocaleString()}</p>
                  <p className="text-[10px] text-gray-400 font-bold uppercase mt-1">Oleh: {p.sellerName}</p>
                </div>
              </div>
              <p className="text-xs text-gray-500 line-clamp-2">{p.description}</p>
              <div className="grid grid-cols-2 gap-3 pt-2">
                <button onClick={() => updateStatus(p.id, 'Approved')} className="bg-green-500 text-white py-2.5 rounded-xl text-xs font-bold shadow-md">Terima</button>
                <button onClick={() => updateStatus(p.id, 'Rejected')} className="bg-red-50 text-red-500 py-2.5 rounded-xl text-xs font-bold">Tolak</button>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
};

export default App;
