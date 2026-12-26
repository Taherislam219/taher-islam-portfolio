import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'admin_cms.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

const ink=Color(0xFFFFF8EE), panel=Color(0xFFFFFFFF), paper=Color(0xFF171923), muted=Color(0xFF66645F), gold=Color(0xFFB78632), line=Color(0xFFE8DDCB);
Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 const url=String.fromEnvironment('SUPABASE_URL');
 const key=String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
 if(url.isNotEmpty&&key.isNotEmpty) await Supabase.initialize(url:url,anonKey:key);
 runApp(const PortfolioApp());
}
class PortfolioApp extends StatelessWidget{
 const PortfolioApp({super.key});
 @override Widget build(BuildContext context)=>MaterialApp(debugShowCheckedModeBanner:false,title:'Taher Islam Jahid — Portfolio',theme:ThemeData(brightness:Brightness.light,scaffoldBackgroundColor:ink,colorScheme:const ColorScheme.light(primary:gold,surface:panel),textTheme:GoogleFonts.dmSansTextTheme(ThemeData.light().textTheme).apply(bodyColor:paper,displayColor:paper),useMaterial3:true),home:const HomePage());
}
class HomePage extends StatefulWidget{const HomePage({super.key});@override State<HomePage> createState()=>_HomePageState();}
class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin{
 late final AnimationController _floatController=AnimationController(vsync:this,duration:const Duration(seconds:4))..repeat(reverse:true);
 @override void dispose(){_floatController.dispose();super.dispose();}
 final keys=List.generate(5,(_)=>GlobalKey());
 Map<String,dynamic>? profile; List<Map<String,dynamic>> projects=[],skills=[],journey=[]; bool loading=true;
 bool get ready=>Supabase.instance.isInitialized;
 @override void initState(){super.initState();load();}
 Future<void> load()async{
  if(!ready){setState(()=>loading=false);return;}
  try{
   final db=Supabase.instance.client;
   final r=await Future.wait([db.from('profiles').select().eq('is_published',true).limit(1),db.from('projects').select().eq('published',true).order('display_order'),db.from('skills').select().eq('published',true).order('display_order'),db.from('experiences').select().eq('published',true).order('start_date',ascending:false)]);
   if(!mounted)return;setState(() { if((r[0] as List).isNotEmpty) profile=Map<String,dynamic>.from((r[0] as List).first); projects=(r[1] as List).map((e)=>Map<String,dynamic>.from(e)).toList(); skills=(r[2] as List).map((e)=>Map<String,dynamic>.from(e)).toList(); journey=(r[3] as List).map((e)=>Map<String,dynamic>.from(e)).toList(); loading=false; });
  }catch(_){if(mounted)setState(()=>loading=false);}
 }
 void jump(int i){if(keys[i].currentContext!=null)Scrollable.ensureVisible(keys[i].currentContext!,duration:const Duration(milliseconds:600),curve:Curves.easeInOut);}
 Future<void> open(String? s)async{if(s==null)return;final u=Uri.tryParse(s);if(u!=null)await launchUrl(u,mode:LaunchMode.externalApplication);}
 @override Widget build(BuildContext context){
  final wide=MediaQuery.sizeOf(context).width>760;final name=profile?['full_name']??'Taher Islam Jahid';final title=profile?['professional_title']??'Software Developer  /  AI & Data Analytics Enthusiast';final bio=profile?['biography']??'I am a Computer Science & Engineering student exploring software engineering, intelligent systems and data. I enjoy turning ideas into useful, thoughtfully built digital experiences.';
  return Scaffold(floatingActionButton:FloatingActionButton.small(backgroundColor:gold,foregroundColor:ink,onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const PortfolioAdminPage())),child:const Icon(Icons.lock_outline)),body:SafeArea(child:loading?const Center(child:CircularProgressIndicator(color:gold)):CustomScrollView(slivers:[
   SliverToBoxAdapter(child:Padding(padding:EdgeInsets.symmetric(horizontal:wide?64:20,vertical:18),child:Row(children:[Text('TJ',style:GoogleFonts.cormorantGaramond(fontSize:38,color:gold,fontWeight:FontWeight.bold)),Container(width:1,height:42,color:paper.withOpacity(.8),margin:const EdgeInsets.symmetric(horizontal:14)),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Taher Islam Jahid',style:GoogleFonts.cormorantGaramond(fontSize:23,color:paper,fontWeight:FontWeight.w600)),const Text('P O R T F O L I O',style:TextStyle(color:muted,fontSize:9,letterSpacing:3))]),const Spacer(),if(wide)...['About','Work','Skills','Journey','Contact'].asMap().entries.map((e)=>TextButton(onPressed:()=>jump(e.key),child:Text(e.value.toUpperCase(),style:const TextStyle(color:muted,fontSize:10,letterSpacing:1.5)))),TextButton(onPressed:()=>open('https://github.com/Taherislam219'),child:const Text('GITHUB ↗',style:TextStyle(color:paper,fontSize:10,letterSpacing:1.4)))]))),
   SliverToBoxAdapter(child:Padding(padding:EdgeInsets.fromLTRB(wide?64:20,wide?46:30,wide?64:20,wide?60:44),child:LayoutBuilder(builder:(context,constraints){
    final desktop=constraints.maxWidth>760;
    final photo=AnimatedBuilder(animation:_floatController,builder:(context,child)=>Transform.translate(offset:Offset(0,-7*_floatController.value),child:child),child:Container(height:desktop?590:390,width:desktop?constraints.maxWidth*.43:double.infinity,alignment:Alignment.bottomCenter,decoration:BoxDecoration(color:const Color(0xFFF5E9D5),borderRadius:BorderRadius.circular(220),border:Border.all(color:const Color(0xFFE8D6B8),width:1.2),boxShadow:[BoxShadow(color:gold.withOpacity(.12),blurRadius:35,spreadRadius:2)]),child:ClipRRect(borderRadius:BorderRadius.circular(220),child:profile?['profile_image']!=null?Image.network(profile!['profile_image'].toString(),fit:BoxFit.contain,errorBuilder:(_,__,___)=>_portraitFallback()):_portraitFallback())));
    final intro=Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[
     const Text('W E L C O M E   T O   M Y   P O R T F O L I O',style:TextStyle(color:Color(0xFF5E4526),fontSize:10,letterSpacing:2.1,fontWeight:FontWeight.w600)),
     Container(width:92,height:2,color:gold,margin:const EdgeInsets.only(top:13,bottom:20)),
     Text(name,style:GoogleFonts.cormorantGaramond(fontSize:desktop?68:48,height:.98,fontWeight:FontWeight.w600,color:paper,letterSpacing:-1.7)),
     const SizedBox(height:22),
     Text(title,style:GoogleFonts.cormorantGaramond(fontSize:desktop?27:23,height:1.15,fontWeight:FontWeight.w600,color:const Color(0xFF8C641F))),
     const SizedBox(height:20),
     ConstrainedBox(constraints:const BoxConstraints(maxWidth:470),child:Text('Building thoughtful digital experiences with modern technologies. Exploring software engineering, AI and data.',style:const TextStyle(color:muted,fontSize:14,height:1.85))),
     const SizedBox(height:28),
     Wrap(spacing:12,runSpacing:12,children:[FilledButton(onPressed:()=>jump(1),style:FilledButton.styleFrom(backgroundColor:const Color(0xFF171923),foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(horizontal:25,vertical:19)),child:const Text('EXPLORE MY WORK  ›',style:TextStyle(fontSize:10,letterSpacing:1.2))),OutlinedButton(onPressed:()=>jump(4),style:OutlinedButton.styleFrom(foregroundColor:paper,side:BorderSide(color:gold),padding:const EdgeInsets.symmetric(horizontal:22,vertical:19)),child:const Text('CONTACT ME',style:TextStyle(fontSize:10,letterSpacing:1.2)))]),
     const SizedBox(height:24),
     Wrap(spacing:20,runSpacing:12,children:[_meta('BASED IN','Bangladesh'),_meta('FOCUS','Software · AI · Data')])
    ]);
    return desktop?Row(crossAxisAlignment:CrossAxisAlignment.center,children:[Expanded(flex:5,child:photo),const SizedBox(width:52),Expanded(flex:6,child:intro)]):Column(children:[photo,const SizedBox(height:38),intro]);
   }))),
   SliverToBoxAdapter(child:Container(color:const Color(0xFFF0E2CC),padding:const EdgeInsets.symmetric(vertical:18),child:const Center(child:Text('MODERN DESIGN   /   SUPABASE POWERED   /   SECURE & RELIABLE   /   FULLY RESPONSIVE',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF76531C),fontSize:9,letterSpacing:1.4,fontWeight:FontWeight.bold))))),
   SliverToBoxAdapter(child:_section(0,'ABOUT',wide,Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('A curious mind, building\none idea at a time.',style:GoogleFonts.cormorantGaramond(fontSize:wide?60:42,height:1.05)),const SizedBox(height:25),Text(bio,style:const TextStyle(color:muted,fontSize:15,height:1.9)),const SizedBox(height:25),Wrap(spacing:50,runSpacing:18,children:[_meta('EDUCATION','BSc · Computer Science & Engineering'),_meta('UNIVERSITY','Leading University')])]))),
   SliverToBoxAdapter(child:_projectsSection(wide)),
   SliverToBoxAdapter(child:_section(2,'CAPABILITIES',wide,skills.isEmpty?_empty('Skills will appear here when published.'):Wrap(spacing:wide?48:22,runSpacing:25,children:skills.map((s)=>SizedBox(width:wide?200:MediaQuery.sizeOf(context).width/2-35,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text((s['category']??'SKILL').toString().toUpperCase(),style:const TextStyle(color:gold,fontSize:9,letterSpacing:1.5)),const SizedBox(height:8),Text(s['name']??'',style:GoogleFonts.cormorantGaramond(fontSize:27))]))).toList()))),
   SliverToBoxAdapter(child:_journeySection(wide)),
   SliverToBoxAdapter(child:_section(4,'GET IN TOUCH',wide,wide?Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Expanded(child:_ContactIntro()),const SizedBox(width:55),const Expanded(child:ContactForm())]):const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_ContactIntro(),SizedBox(height:28),ContactForm()]))),
   SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.all(24),child:Row(children:[const Text('© 2026 TAHER ISLAM JAHID',style:TextStyle(color:muted,fontSize:9,letterSpacing:1.5)),const Spacer(),const Text('BUILT WITH CURIOSITY.',style:TextStyle(color:gold,fontSize:9,letterSpacing:1.5))])))
  ])));
 }

 Widget _portraitFallback()=>Container(color:const Color(0xFFF5E9D5),alignment:Alignment.center,child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.person_outline,size:100,color:gold.withOpacity(.55)),const Text('PROFILE PHOTO',style:TextStyle(color:muted,fontSize:9,letterSpacing:2))]));
 Widget _projectsSection(bool wide)=>_section(1,'SELECTED WORK',wide,
  projects.isEmpty
   ?_empty('Projects will appear here when published from the admin dashboard.')
   :GridView.builder(
    shrinkWrap:true,
    physics:const NeverScrollableScrollPhysics(),
    itemCount:projects.length,
    gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(
     crossAxisCount:wide?2:1,
     crossAxisSpacing:20,
     mainAxisSpacing:20,
     mainAxisExtent:265,
    ),
    itemBuilder:(context,index){
     final project=projects[index];
     return Container(
      padding:const EdgeInsets.all(24),
      decoration:BoxDecoration(color:panel,border:Border.all(color:const Color(0xFFE8DDCB))),
      child:Column(
       crossAxisAlignment:CrossAxisAlignment.start,
       children:[
        Row(children:[
         Text((project['category']??'PROJECT').toString().toUpperCase(),style:const TextStyle(color:gold,fontSize:9,letterSpacing:1.7)),
         const Spacer(),
         if(project['featured']==true)const Icon(Icons.star,color:gold,size:14),
        ]),
        const Spacer(),
        Text((project['title']??'').toString(),style:GoogleFonts.cormorantGaramond(fontSize:34)),
        const SizedBox(height:8),
        Text((project['description']??'').toString(),maxLines:3,overflow:TextOverflow.ellipsis,style:const TextStyle(color:muted,fontSize:12,height:1.6)),
        const SizedBox(height:12),
        Wrap(spacing:6,children:((project['technologies'] as List?)??[]).take(4).map((tech)=>_tag(tech.toString())).toList()),
        const Spacer(),
        Row(children:[
         if(project['github_url']!=null)TextButton(onPressed:()=>open(project['github_url'].toString()),child:const Text('SOURCE ↗',style:TextStyle(color:gold,fontSize:10))),
         if(project['live_demo_url']!=null)TextButton(onPressed:()=>open(project['live_demo_url'].toString()),child:const Text('LIVE ↗',style:TextStyle(color:paper,fontSize:10))),
        ]),
       ],
      ),
     );
    },
   ),
 );

 Widget _journeySection(bool wide)=>_section(3,'THE JOURNEY',wide,
  journey.isEmpty
   ?_empty('Education and experience will appear here when published.')
   :Column(
    children:journey.map((entry)=>Container(
     width:double.infinity,
     padding:const EdgeInsets.symmetric(vertical:20),
     decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:Color(0xFF36352F)))),
     child:Column(
      crossAxisAlignment:CrossAxisAlignment.start,
      children:[
       Text((entry['title']??'').toString(),style:GoogleFonts.cormorantGaramond(fontSize:29)),
       Text((entry['organization']??'').toString(),style:const TextStyle(color:gold,fontSize:12)),
       const SizedBox(height:8),
       Text((entry['description']??'').toString(),style:const TextStyle(color:muted,height:1.6)),
       const SizedBox(height:8),
       Text('${entry['start_date']??''} — ${entry['end_date']??'Present'}',style:const TextStyle(color:muted,fontSize:10)),
      ],
     ),
    )).toList(),
   ),
 );
 Widget _section(int i,String title,bool wide,Widget child)=>Container(key:keys[i],padding:EdgeInsets.fromLTRB(wide?72:22,wide?82:60,wide?72:22,wide?82:60),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('0'+(i+1).toString()+' / '+title,style:const TextStyle(color:gold,fontSize:10,letterSpacing:2)),const SizedBox(height:24),child]));
 static Widget _meta(String a,String b)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(a,style:const TextStyle(color:gold,fontSize:9,letterSpacing:1.5)),const SizedBox(height:7),Text(b,style:const TextStyle(color:muted,fontSize:11))]);
 static Widget _empty(String s)=>Container(width:double.infinity,padding:const EdgeInsets.all(24),decoration:BoxDecoration(border:Border.all(color:const Color(0xFF36352F))),child:Text(s,style:const TextStyle(color:muted,height:1.7)));
 static Widget _tag(String s)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(border:Border.all(color:const Color(0xFFE0D3BF))),child:Text(s,style:const TextStyle(color:muted,fontSize:9)));
}
class _Dot extends StatelessWidget{const _Dot();@override Widget build(BuildContext context)=>Container(width:7,height:7,decoration:const BoxDecoration(color:gold,shape:BoxShape.circle));}
class _ContactIntro extends StatelessWidget{const _ContactIntro();@override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Have an idea?\nLet’s make it real.',style:GoogleFonts.cormorantGaramond(fontSize:52,height:1)),const SizedBox(height:18),const Text('For collaborations, opportunities or just a good conversation.',style:TextStyle(color:muted,height:1.8))]);}
class ContactForm extends StatefulWidget{const ContactForm({super.key});@override State<ContactForm> createState()=>_ContactFormState();}
class _ContactFormState extends State<ContactForm>{
 final form=GlobalKey<FormState>();final name=TextEditingController(),email=TextEditingController(),subject=TextEditingController(),message=TextEditingController();bool sending=false;String? status;
 @override void dispose(){name.dispose();email.dispose();subject.dispose();message.dispose();super.dispose();}
 Future<void> send()async{
  if(!form.currentState!.validate())return;
  if(!Supabase.instance.isInitialized){setState(()=>status='Contact form is not configured yet.');return;}
  setState(()=>sending=true);
  try{await Supabase.instance.client.from('messages').insert({'sender_name':name.text.trim(),'sender_email':email.text.trim(),'subject':subject.text.trim(),'message':message.text.trim()});if(!mounted)return;setState(()=>status='Message received. Thank you — I’ll be in touch.');form.currentState!.reset();name.clear();email.clear();subject.clear();message.clear();}
  catch(_){if(mounted)setState(()=>status='Could not send right now. Please try again later.');}
  if(mounted)setState(()=>sending=false);
 }
 @override Widget build(BuildContext context)=>Form(key:form,child:Column(children:[_field(name,'YOUR NAME'),const SizedBox(height:13),_field(email,'EMAIL ADDRESS',mail:true),const SizedBox(height:13),_field(subject,'SUBJECT'),const SizedBox(height:13),_field(message,'YOUR MESSAGE',lines:5),const SizedBox(height:17),Align(alignment:Alignment.centerLeft,child:FilledButton(onPressed:sending?null:send,style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:ink,padding:const EdgeInsets.symmetric(horizontal:24,vertical:17)),child:sending?const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2)):const Text('SEND MESSAGE ↗',style:TextStyle(fontSize:10,letterSpacing:1.4)))),if(status!=null)Padding(padding:const EdgeInsets.only(top:12),child:Text(status!,style:const TextStyle(color:gold,fontSize:12)))]));
 Widget _field(TextEditingController c,String label,{bool mail=false,int lines=1})=>TextFormField(controller:c,maxLines:lines,keyboardType:mail?TextInputType.emailAddress:TextInputType.text,validator:(v){final x=v?.trim()??'';if(x.isEmpty)return 'Please complete this field';if(mail&&!RegExp(r'^[^@]+@[^@]+\\.[^@]+$').hasMatch(x))return 'Enter a valid email';if(lines>1&&x.length<10)return 'Please add a little more detail';return null;},style:const TextStyle(color:paper,fontSize:13),decoration:InputDecoration(labelText:label,labelStyle:const TextStyle(color:muted,fontSize:9,letterSpacing:1.5),filled:true,fillColor:panel,border:const OutlineInputBorder(borderSide:BorderSide(color:Color(0xFFE0D3BF))),enabledBorder:const OutlineInputBorder(borderSide:BorderSide(color:Color(0xFF393831))),focusedBorder:const OutlineInputBorder(borderSide:BorderSide(color:gold))));
}
class AdminPage extends StatefulWidget{const AdminPage({super.key});@override State<AdminPage> createState()=>_AdminPageState();}
class _AdminPageState extends State<AdminPage>{
 final email=TextEditingController(),password=TextEditingController();bool busy=false;String? error;List<Map<String,dynamic>> messages=[];
 bool get signed=>Supabase.instance.isInitialized&&Supabase.instance.client.auth.currentUser!=null;
 Future<void> login()async{setState(()=>busy=true);try{await Supabase.instance.client.auth.signInWithPassword(email:email.text.trim(),password:password.text);await load();}catch(_){setState(()=>error='Sign in failed. Check your credentials and admin role.');}if(mounted)setState(()=>busy=false);}
 Future<void> load()async{try{final rows=await Supabase.instance.client.from('messages').select().order('created_at',ascending:false);if(mounted)setState(()=>messages=rows.map((e)=>Map<String,dynamic>.from(e)).toList());}catch(_){if(mounted)setState(()=>error='This account does not have admin permissions.');}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(backgroundColor:ink,foregroundColor:paper,title:const Text('PORTFOLIO / ADMIN',style:TextStyle(fontSize:11,letterSpacing:2)),actions:[if(signed)TextButton(onPressed:()async{await Supabase.instance.client.auth.signOut();setState(()=>messages=[]);},child:const Text('SIGN OUT'))]),body:Padding(padding:const EdgeInsets.all(24),child:!Supabase.instance.isInitialized?const Center(child:Text('Supabase is not configured.')):signed?_dashboard():Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:420),child:Column(mainAxisSize:MainAxisSize.min,children:[Text('Welcome back.',style:GoogleFonts.cormorantGaramond(fontSize:42)),const SizedBox(height:8),const Text('Sign in with your portfolio admin account.',style:TextStyle(color:muted)),const SizedBox(height:24),TextField(controller:email,decoration:const InputDecoration(labelText:'EMAIL')),const SizedBox(height:12),TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'PASSWORD')),const SizedBox(height:20),FilledButton(onPressed:busy?null:login,child:busy?const CircularProgressIndicator():const Text('SIGN IN')),if(error!=null)Padding(padding:const EdgeInsets.all(12),child:Text(error!,style:const TextStyle(color:gold)))])))));
 Future<void> _uploadPhoto() async {
  try {
   final picked=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:92);
   if(picked==null)return;
   setState(()=>busy=true);
   final bytes=await picked.readAsBytes();
   final ext=picked.name.split('.').last.toLowerCase();
   final contentType=ext=='png'?'image/png':ext=='webp'?'image/webp':'image/jpeg';
   final path='profile/taher-profile-${DateTime.now().millisecondsSinceEpoch}.${ext.isEmpty?'jpg':ext}';
   final storage=Supabase.instance.client.storage.from('portfolio-media');
   await storage.uploadBinary(path,bytes,fileOptions:FileOptions(upsert:true,contentType:contentType));
   final publicUrl=storage.getPublicUrl(path);
   await Supabase.instance.client.from('profiles').update({'profile_image':publicUrl,'updated_at':DateTime.now().toIso8601String()}).eq('is_published',true);
   if(mounted)setState(()=>error='Profile photo updated. Refresh the public homepage to see it.');
  }catch(e){if(mounted)setState(()=>error='Photo upload failed. Check the portfolio-media storage permissions.');}
  if(mounted)setState(()=>busy=false);
 }
 Widget _dashboard()=>ListView(children:<Widget>[
  Text('Admin Dashboard',style:GoogleFonts.cormorantGaramond(fontSize:38,color:paper)),
  const SizedBox(height:12),
  Align(alignment:Alignment.centerLeft,child:FilledButton.icon(onPressed:busy?null:_uploadPhoto,icon:const Icon(Icons.photo_camera_outlined),label:const Text('UPDATE PROFILE PHOTO'),style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:ink))),
  if(error!=null)Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Text(error!,style:const TextStyle(color:gold))),
  Text('${messages.length} messages',style:const TextStyle(color:muted)),
  const SizedBox(height:18),
  for(final m in messages)
   Card(color:panel,child:ListTile(
    title:Text((m['subject']??'').toString()),
    subtitle:Text('${m['sender_name']??''} · ${m['sender_email']??''}\n${m['message']??''}',maxLines:3,overflow:TextOverflow.ellipsis),
    trailing:PopupMenuButton<String>(
     onSelected:(v)async{
      await Supabase.instance.client.from('messages').update({'status':v}).eq('id',m['id']);
      await load();
     },
     itemBuilder:(_)=>const [
      PopupMenuItem(value:'read',child:Text('Mark read')),
      PopupMenuItem(value:'archived',child:Text('Archive')),
     ],
     child:const Icon(Icons.more_vert),
    ),
   )),
 ]);}
