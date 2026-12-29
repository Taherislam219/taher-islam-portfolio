import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const gold=Color(0xFFB78632), paper=Color(0xFF171923), cream=Color(0xFFFFF8EE), muted=Color(0xFF77736B);
class PortfolioAdminPage extends StatefulWidget { const PortfolioAdminPage({super.key}); @override State<PortfolioAdminPage> createState()=>_PortfolioAdminPageState(); }
class _PortfolioAdminPageState extends State<PortfolioAdminPage> {
 final db=Supabase.instance.client; final emailController=TextEditingController(); bool loading=true,busy=false,admin=false,linkSent=false; String? error; int tab=0;
 Map<String,dynamic>? profile; List<Map<String,dynamic>> projects=[],skills=[],journey=[],certs=[],messages=[];
 final tabs=['Overview','Profile','Projects','Skills','Journey','Certificates','Messages'];
 @override void initState(){super.initState();bootstrap();}
 List<Map<String,dynamic>> maps(dynamic x)=>(x as List).map((e)=>Map<String,dynamic>.from(e)).toList();
 Future<void> bootstrap() async {try{final u=db.auth.currentUser;if(u==null){setState(()=>loading=false);return;}final r=await db.from('user_roles').select('role').eq('user_id',u.id).maybeSingle();if(r?['role']!='admin'){setState(()=>{error='This account is not an administrator.',loading=false});return;}admin=true;await load();}catch(_){setState(()=>{error='Could not verify administrator access.',loading=false});}}
 Future<void> load() async {try{final r=await Future.wait([db.from('profiles').select().eq('is_published',true).limit(1),db.from('projects').select().order('display_order'),db.from('skills').select().order('display_order'),db.from('experiences').select().order('display_order'),db.from('certifications').select().order('display_order'),db.from('messages').select().order('created_at',ascending:false)]);if(!mounted)return;setState(()=>{profile=(r[0] as List).isEmpty?null:Map<String,dynamic>.from((r[0] as List).first),projects=maps(r[1]),skills=maps(r[2]),journey=maps(r[3]),certs=maps(r[4]),messages=maps(r[5]),loading=false,error=null});}catch(_){setState(()=>{loading=false,error='Could not load dashboard data. Check Supabase permissions.'});}}
 void note(String s)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s),backgroundColor:paper));
 Future<void> requestMagicLink() async {
  final email=emailController.text.trim();
  if(email.isEmpty || !email.contains('@') || !email.substring(email.indexOf('@')+1).contains('.')){
   setState(()=>error='Enter a valid administrator email address.');
   return;
  }
  setState(()=>{busy=true,error=null,linkSent=false});
  try{
   await db.auth.signInWithOtp(
    email:email,
    emailRedirectTo:Uri.base.resolve('/admin').toString(),
    shouldCreateUser:false,
   );
   if(mounted)setState(()=>linkSent=true);
  }on AuthException catch(x){
   if(mounted)setState(()=>error=x.message);
  }catch(_){
   if(mounted)setState(()=>error='Could not send the access link. Please try again.');
  }finally{
   if(mounted)setState(()=>busy=false);
  }
 }
 @override void dispose(){emailController.dispose();super.dispose();}
 Future<void> signOut() async {await db.auth.signOut();if(mounted)setState(()=>{admin=false,profile=null,projects=[],skills=[],journey=[],certs=[],messages=[],error=null});}
 Future<void> photo() async {
  if (profile == null) {
    note('Create and save your profile before adding a photo.');
    return;
  }
  try {
    final selected = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (selected == null) return;

    final bytes = await selected.readAsBytes();
    if (!mounted) return;

    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cream,
        title: Text(
          'Review profile photo',
          style: GoogleFonts.cormorantGaramond(fontSize: 28, color: paper),
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 300,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5E9D5),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE8D6B8)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.memory(bytes, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your current live photo will remain unchanged unless you approve this image.',
                style: TextStyle(color: muted, height: 1.5),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: gold),
            child: const Text('APPROVE & PUBLISH'),
          ),
        ],
      ),
    );

    if (approved != true || !mounted) return;

    setState(() => busy = true);
    final extension = selected.name.split('.').last.toLowerCase();
    final ext = ['jpg', 'jpeg', 'png', 'webp'].contains(extension)
        ? extension
        : 'jpg';
    final storagePath =
        'profile/taher-${DateTime.now().millisecondsSinceEpoch}.$ext';
    final storage = db.storage.from('portfolio-media');
    var uploaded = false;

    try {
      await storage.uploadBinary(
        storagePath,
        bytes,
        fileOptions: FileOptions(
          contentType: ext == 'png'
              ? 'image/png'
              : ext == 'webp'
                  ? 'image/webp'
                  : 'image/jpeg',
        ),
      );
      uploaded = true;
      await db
          .from('profiles')
          .update({'profile_image': storage.getPublicUrl(storagePath)})
          .eq('id', profile!['id']);
      await load();
      note('Approved photo published successfully.');
    } catch (_) {
      if (uploaded) {
        try {
          await storage.remove([storagePath]);
        } catch (_) {}
      }
      rethrow;
    }
  } catch (_) {
    if (mounted) note('Photo update failed. Your previous live photo was kept.');
  } finally {
    if (mounted) setState(() => busy = false);
  }
 }
 Future<Map<String,String>?> form(String title, List<F> fields) async {
  final controllers = <String, TextEditingController>{
    for (final field in fields)
      field.key: TextEditingController(text: field.initial),
  };
  final formKey = GlobalKey<FormState>();

  try {
    return await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cream,
        title: Text(
          title,
          style: GoogleFonts.cormorantGaramond(fontSize: 28),
        ),
        content: SizedBox(
          width: 460,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final field in fields)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextFormField(
                        controller: controllers[field.key],
                        maxLines: field.lines,
                        decoration: InputDecoration(
                          labelText: field.label,
                          border: const OutlineInputBorder(),
                        ),
                        validator: field.required
                            ? (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Required';
                                }
                                return null;
                              }
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(
                  dialogContext,
                  {
                    for (final field in fields)
                      field.key: controllers[field.key]!.text,
                  },
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: gold),
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
  } finally {
    for (final controller in controllers.values) {
      controller.dispose();
    }
  }
 }
 Future<void> saveRecord(String table,Map<String,dynamic>? row,List<F> fields,{bool listTech=false}) async {final fs=fields.map((f)=>F(f.key,f.label,row?[f.key] is List?(row![f.key] as List).join(', '):(row?[f.key]??f.initial).toString(),f.lines,f.required)).toList();final v=await form(row==null?'Add '+table:'Edit '+table,fs);if(v==null)return;final data=<String,dynamic>{};for(final f in fields){final s=v[f.key]!.trim();if(listTech&&f.key=='technologies')data[f.key]=s.isEmpty?<String>[]:s.split(',').map((x)=>x.trim()).where((x)=>x.isNotEmpty).toList();else if(['start_date','end_date','issue_date'].contains(f.key))data[f.key]=s.isEmpty?null:s;else if(f.key=='display_order')data[f.key]=int.tryParse(s)??0;else data[f.key]=s;}if(row==null){await db.from(table).insert(data);}else{await db.from(table).update(data).eq('id',row['id']);}await load();note('Saved.');}
 Future<void> editProfile() async {final p=profile??{};final fs=[F('full_name','Full name',p['full_name']??'Taher Islam Jahid'),F('professional_title','Professional title',p['professional_title']??''),F('biography','Biography',p['biography']??'',4),F('email','Public email',p['email']??''),F('location','Location',p['location']??'Bangladesh'),F('linkedin_url','LinkedIn URL',p['linkedin_url']??''),F('github_url','GitHub URL',p['github_url']??'')];final v=await form('Edit profile',fs);if(v==null)return;final data={...v,'updated_at':DateTime.now().toIso8601String()};if(profile==null){await db.from('profiles').insert({...data,'is_published':true});}else{await db.from('profiles').update(data).eq('id',profile!['id']);}await load();note('Profile saved.');}
 Future<void> remove(String table,Map<String,dynamic> row) async {final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Delete item?'),content:const Text('This cannot be undone.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Delete'))]));if(yes==true){await db.from(table).delete().eq('id',row['id']);await load();}}
 Future<void> toggle(String table,Map<String,dynamic> row,String key) async {await db.from(table).update({key:row[key]!=true}).eq('id',row['id']);await load();}
 Future<void> messageStatus(Map<String,dynamic> m,String s) async {await db.from('messages').update({'status':s}).eq('id',m['id']);await load();}
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:cream,appBar:AppBar(backgroundColor:cream,foregroundColor:paper,title:Text('TAHER / ADMIN STUDIO',style:GoogleFonts.dmSans(fontSize:11,letterSpacing:2)),actions:[if(admin)IconButton(onPressed:load,icon:const Icon(Icons.refresh)),if(admin)TextButton(onPressed:signOut,child:const Text('SIGN OUT'))]),body:loading?const Center(child:CircularProgressIndicator(color:gold)):!admin?loginView():Row(children:[if(MediaQuery.sizeOf(context).width>760)Container(width:205,color:paper,child:Column(children:[Padding(padding:const EdgeInsets.all(22),child:Text('TJ',style:GoogleFonts.cormorantGaramond(fontSize:42,color:gold))),for(int i=0;i<tabs.length;i++)ListTile(selected:tab==i,selectedTileColor:Colors.white12,leading:const Icon(Icons.circle_outlined,color:Colors.white70,size:17),title:Text(tabs[i],style:TextStyle(color:tab==i?Colors.white:Colors.white70,fontSize:12)),onTap:()=>setState(()=>tab=i))])),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Padding(padding:const EdgeInsets.all(20),child:Text('Control your portfolio.',style:GoogleFonts.cormorantGaramond(fontSize:36))),if(error!=null)Text(error!,style:const TextStyle(color:Colors.red)),if(MediaQuery.sizeOf(context).width<=760)SizedBox(height:45,child:ListView(scrollDirection:Axis.horizontal,children:[for(int i=0;i<tabs.length;i++)Padding(padding:const EdgeInsets.symmetric(horizontal:3),child:ChoiceChip(label:Text(tabs[i]),selected:tab==i,onSelected:(_)=>setState(()=>tab=i)))])),Expanded(child:busy?const Center(child:CircularProgressIndicator(color:gold)):body())]))]));
 Widget loginView(){return Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:390),child:Card(color:Colors.white,child:Padding(padding:const EdgeInsets.all(30),child:Column(mainAxisSize:MainAxisSize.min,children:[
  const Icon(Icons.mark_email_read_outlined,color:gold,size:34),
  Text('Private access.',style:GoogleFonts.cormorantGaramond(fontSize:39,color:paper)),
  const Text('Enter your administrator email. Supabase will send you a secure, one-time sign-in link.',textAlign:TextAlign.center,style:TextStyle(color:muted,height:1.6)),
  const SizedBox(height:22),
  TextField(controller:emailController,keyboardType:TextInputType.emailAddress,autofillHints:const [AutofillHints.email],decoration:const InputDecoration(labelText:'ADMIN EMAIL',border:OutlineInputBorder())),
  if(error!=null)Padding(padding:const EdgeInsets.only(top:12),child:Text(error!,textAlign:TextAlign.center,style:const TextStyle(color:Colors.red))),
  if(linkSent)const Padding(padding:EdgeInsets.only(top:12),child:Text('If this email belongs to an existing account, a sign-in link has been sent. Check your inbox.',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF47734A),height:1.5))),
  const SizedBox(height:18),
  SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:requestMagicLink,style:FilledButton.styleFrom(backgroundColor:paper,padding:const EdgeInsets.symmetric(vertical:16)),child:busy?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)):const Text('EMAIL ME AN ACCESS LINK'))),
 ])))));}
 Widget head(String s)=>Padding(padding:const EdgeInsets.only(bottom:15),child:Text(s,style:GoogleFonts.cormorantGaramond(fontSize:29,color:paper)));
 Widget card(Widget w)=>Container(width:double.infinity,padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:Colors.white,border:Border.all(color:const Color(0xFFE8DDCB))),child:w);
 Widget body()=>RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(22),children:switch(tab){
  0=>[head('Overview'),Wrap(spacing:10,runSpacing:10,children:[stat('Projects',projects.length),stat('Skills',skills.length),stat('Journey',journey.length),stat('Unread',messages.where((m)=>m['status']=='unread').length)]),const SizedBox(height:20),head('Quick actions'),Wrap(spacing:8,children:[OutlinedButton(onPressed:()=>setState(()=>tab=1),child:const Text('Edit profile')),OutlinedButton(onPressed:()=>setState(()=>tab=2),child:const Text('Projects')),OutlinedButton(onPressed:()=>setState(()=>tab=6),child:const Text('Inbox'))])],
  1=>[head('Public profile'),Row(children:[CircleAvatar(radius:42,backgroundImage:profile?['profile_image']==null?null:NetworkImage(profile!['profile_image']),child:profile?['profile_image']==null?const Icon(Icons.person,color:gold):null),const SizedBox(width:15),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(profile?['full_name']??'Taher Islam Jahid',style:GoogleFonts.cormorantGaramond(fontSize:25)),Text(profile?['professional_title']??'',style:const TextStyle(color:muted)),Wrap(children:[TextButton(onPressed:photo,child:const Text('REPLACE PHOTO')),TextButton(onPressed:editProfile,child:const Text('EDIT DETAILS'))])]))]),card(Text(profile?['biography']??'Add a biography.',style:const TextStyle(color:muted,height:1.6)))],
  2=>records('Projects',projects,'projects',[F('title','Title'),F('slug','Slug'),F('description','Description','',3),F('technologies','Technologies (comma separated)'),F('thumbnail_url','Thumbnail URL'),F('github_url','GitHub URL'),F('live_demo_url','Live demo URL'),F('category','Category','Development'),F('display_order','Display order','0')],true),
  3=>records('Skills',skills,'skills',[F('name','Skill name'),F('category','Category','General'),F('display_order','Display order','0')]),
  4=>records('Education & experience',journey,'experiences',[F('title','Title / degree'),F('organization','Institution / organization'),F('description','Description','',3),F('start_date','Start date YYYY-MM-DD','',1,false),F('end_date','End date YYYY-MM-DD','',1,false),F('experience_type','Type','Education'),F('display_order','Display order','0')]),
  5=>records('Certificates',certs,'certifications',[F('title','Certificate title'),F('issuer','Issuer'),F('issue_date','Issue date YYYY-MM-DD','',1,false),F('credential_url','Credential URL','',1,false),F('display_order','Display order','0')]),
  _=>inbox(),
 }));
 Widget stat(String s,int n)=>SizedBox(width:150,child:card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(n.toString(),style:GoogleFonts.cormorantGaramond(fontSize:32)),Text(s.toUpperCase(),style:const TextStyle(color:muted,fontSize:9))])));
 List<Widget> records(String title,List<Map<String,dynamic>> rows,String table,List<F> fields,[bool tech=false])=>[head(title),Align(alignment:Alignment.centerLeft,child:FilledButton(onPressed:()=>saveRecord(table,null,fields,listTech:tech),style:FilledButton.styleFrom(backgroundColor:paper),child:const Text('+ ADD NEW'))),if(rows.isEmpty)card(const Text('No entries yet. Add your first item.')),for(final row in rows)Card(color:Colors.white,elevation:0,child:ListTile(title:Text((row['title']??row['name']??'').toString()),subtitle:Text((row['category']??row['organization']??row['issuer']??'').toString()+' · '+(row['published']==true?'Published':'Draft')),trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='edit')await saveRecord(table,row,fields,listTech:tech);if(v=='delete')await remove(table,row);if(v=='publish')await toggle(table,row,'published');if(v=='feature')await toggle(table,row,'featured');},itemBuilder:(_)=>[const PopupMenuItem(value:'edit',child:Text('Edit')),const PopupMenuItem(value:'publish',child:Text('Toggle publish')),if(tech)const PopupMenuItem(value:'feature',child:Text('Toggle featured')),const PopupMenuItem(value:'delete',child:Text('Delete'))])))];
 List<Widget> inbox()=>[head('Inbox & enquiries'),if(messages.isEmpty)card(const Text('No messages received yet.')),for(final m in messages)card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(m['subject']??'No subject',style:GoogleFonts.cormorantGaramond(fontSize:23)),Text((m['sender_name']??'').toString()+' · '+(m['sender_email']??'').toString()+' · '+(m['status']??'unread').toString().toUpperCase(),style:const TextStyle(color:gold,fontSize:11)),const SizedBox(height:8),Text(m['message']??'',style:const TextStyle(color:muted,height:1.5)),Wrap(children:[TextButton(onPressed:()=>messageStatus(m,'read'),child:const Text('MARK READ')),TextButton(onPressed:()=>messageStatus(m,'replied'),child:const Text('MARK REPLIED')),TextButton(onPressed:()=>messageStatus(m,'archived'),child:const Text('ARCHIVE'))])]))];
}
class F {final String key,label,initial;final int lines;final bool required;const F(this.key,this.label,[this.initial='',this.lines=1,this.required=true]);}
).hasMatch(email)){
   setState(()=>error='Enter a valid administrator email address.');
   return;
  }
  setState(()=>{busy=true,error=null,linkSent=false});
  try{
   await db.auth.signInWithOtp(
    email:email,
    emailRedirectTo:Uri.base.resolve('/admin').toString(),
    shouldCreateUser:false,
   );
   if(mounted)setState(()=>linkSent=true);
  }on AuthException catch(x){
   if(mounted)setState(()=>error=x.message);
  }catch(_){
   if(mounted)setState(()=>error='Could not send the access link. Please try again.');
  }finally{
   if(mounted)setState(()=>busy=false);
  }
 }
 @override void dispose(){emailController.dispose();super.dispose();}
 Future<void> signOut() async {await db.auth.signOut();if(mounted)setState(()=>{admin=false,profile=null,projects=[],skills=[],journey=[],certs=[],messages=[],error=null});}
 Future<void> photo() async {
  if (profile == null) {
    note('Create and save your profile before adding a photo.');
    return;
  }
  try {
    final selected = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (selected == null) return;

    final bytes = await selected.readAsBytes();
    if (!mounted) return;

    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cream,
        title: Text(
          'Review profile photo',
          style: GoogleFonts.cormorantGaramond(fontSize: 28, color: paper),
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 300,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5E9D5),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE8D6B8)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.memory(bytes, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your current live photo will remain unchanged unless you approve this image.',
                style: TextStyle(color: muted, height: 1.5),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: gold),
            child: const Text('APPROVE & PUBLISH'),
          ),
        ],
      ),
    );

    if (approved != true || !mounted) return;

    setState(() => busy = true);
    final extension = selected.name.split('.').last.toLowerCase();
    final ext = ['jpg', 'jpeg', 'png', 'webp'].contains(extension)
        ? extension
        : 'jpg';
    final storagePath =
        'profile/taher-${DateTime.now().millisecondsSinceEpoch}.$ext';
    final storage = db.storage.from('portfolio-media');
    var uploaded = false;

    try {
      await storage.uploadBinary(
        storagePath,
        bytes,
        fileOptions: FileOptions(
          contentType: ext == 'png'
              ? 'image/png'
              : ext == 'webp'
                  ? 'image/webp'
                  : 'image/jpeg',
        ),
      );
      uploaded = true;
      await db
          .from('profiles')
          .update({'profile_image': storage.getPublicUrl(storagePath)})
          .eq('id', profile!['id']);
      await load();
      note('Approved photo published successfully.');
    } catch (_) {
      if (uploaded) {
        try {
          await storage.remove([storagePath]);
        } catch (_) {}
      }
      rethrow;
    }
  } catch (_) {
    if (mounted) note('Photo update failed. Your previous live photo was kept.');
  } finally {
    if (mounted) setState(() => busy = false);
  }
 }
 Future<Map<String,String>?> form(String title, List<F> fields) async {
  final controllers = <String, TextEditingController>{
    for (final field in fields)
      field.key: TextEditingController(text: field.initial),
  };
  final formKey = GlobalKey<FormState>();

  try {
    return await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cream,
        title: Text(
          title,
          style: GoogleFonts.cormorantGaramond(fontSize: 28),
        ),
        content: SizedBox(
          width: 460,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final field in fields)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextFormField(
                        controller: controllers[field.key],
                        maxLines: field.lines,
                        decoration: InputDecoration(
                          labelText: field.label,
                          border: const OutlineInputBorder(),
                        ),
                        validator: field.required
                            ? (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Required';
                                }
                                return null;
                              }
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(
                  dialogContext,
                  {
                    for (final field in fields)
                      field.key: controllers[field.key]!.text,
                  },
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: gold),
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
  } finally {
    for (final controller in controllers.values) {
      controller.dispose();
    }
  }
 }
 Future<void> saveRecord(String table,Map<String,dynamic>? row,List<F> fields,{bool listTech=false}) async {final fs=fields.map((f)=>F(f.key,f.label,row?[f.key] is List?(row![f.key] as List).join(', '):(row?[f.key]??f.initial).toString(),f.lines,f.required)).toList();final v=await form(row==null?'Add '+table:'Edit '+table,fs);if(v==null)return;final data=<String,dynamic>{};for(final f in fields){final s=v[f.key]!.trim();if(listTech&&f.key=='technologies')data[f.key]=s.isEmpty?<String>[]:s.split(',').map((x)=>x.trim()).where((x)=>x.isNotEmpty).toList();else if(['start_date','end_date','issue_date'].contains(f.key))data[f.key]=s.isEmpty?null:s;else if(f.key=='display_order')data[f.key]=int.tryParse(s)??0;else data[f.key]=s;}if(row==null){await db.from(table).insert(data);}else{await db.from(table).update(data).eq('id',row['id']);}await load();note('Saved.');}
 Future<void> editProfile() async {final p=profile??{};final fs=[F('full_name','Full name',p['full_name']??'Taher Islam Jahid'),F('professional_title','Professional title',p['professional_title']??''),F('biography','Biography',p['biography']??'',4),F('email','Public email',p['email']??''),F('location','Location',p['location']??'Bangladesh'),F('linkedin_url','LinkedIn URL',p['linkedin_url']??''),F('github_url','GitHub URL',p['github_url']??'')];final v=await form('Edit profile',fs);if(v==null)return;final data={...v,'updated_at':DateTime.now().toIso8601String()};if(profile==null){await db.from('profiles').insert({...data,'is_published':true});}else{await db.from('profiles').update(data).eq('id',profile!['id']);}await load();note('Profile saved.');}
 Future<void> remove(String table,Map<String,dynamic> row) async {final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Delete item?'),content:const Text('This cannot be undone.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Delete'))]));if(yes==true){await db.from(table).delete().eq('id',row['id']);await load();}}
 Future<void> toggle(String table,Map<String,dynamic> row,String key) async {await db.from(table).update({key:row[key]!=true}).eq('id',row['id']);await load();}
 Future<void> messageStatus(Map<String,dynamic> m,String s) async {await db.from('messages').update({'status':s}).eq('id',m['id']);await load();}
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:cream,appBar:AppBar(backgroundColor:cream,foregroundColor:paper,title:Text('TAHER / ADMIN STUDIO',style:GoogleFonts.dmSans(fontSize:11,letterSpacing:2)),actions:[if(admin)IconButton(onPressed:load,icon:const Icon(Icons.refresh)),if(admin)TextButton(onPressed:signOut,child:const Text('SIGN OUT'))]),body:loading?const Center(child:CircularProgressIndicator(color:gold)):!admin?loginView():Row(children:[if(MediaQuery.sizeOf(context).width>760)Container(width:205,color:paper,child:Column(children:[Padding(padding:const EdgeInsets.all(22),child:Text('TJ',style:GoogleFonts.cormorantGaramond(fontSize:42,color:gold))),for(int i=0;i<tabs.length;i++)ListTile(selected:tab==i,selectedTileColor:Colors.white12,leading:const Icon(Icons.circle_outlined,color:Colors.white70,size:17),title:Text(tabs[i],style:TextStyle(color:tab==i?Colors.white:Colors.white70,fontSize:12)),onTap:()=>setState(()=>tab=i))])),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Padding(padding:const EdgeInsets.all(20),child:Text('Control your portfolio.',style:GoogleFonts.cormorantGaramond(fontSize:36))),if(error!=null)Text(error!,style:const TextStyle(color:Colors.red)),if(MediaQuery.sizeOf(context).width<=760)SizedBox(height:45,child:ListView(scrollDirection:Axis.horizontal,children:[for(int i=0;i<tabs.length;i++)Padding(padding:const EdgeInsets.symmetric(horizontal:3),child:ChoiceChip(label:Text(tabs[i]),selected:tab==i,onSelected:(_)=>setState(()=>tab=i)))])),Expanded(child:busy?const Center(child:CircularProgressIndicator(color:gold)):body())]))]));
 Widget loginView(){final e=TextEditingController(),p=TextEditingController();return Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:380),child:Card(color:Colors.white,child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.lock_outline,color:gold,size:32),Text('Welcome back.',style:GoogleFonts.cormorantGaramond(fontSize:38)),const Text('Administrator sign in',style:TextStyle(color:muted)),const SizedBox(height:20),TextField(controller:e,decoration:const InputDecoration(labelText:'EMAIL',border:OutlineInputBorder())),const SizedBox(height:12),TextField(controller:p,obscureText:true,decoration:const InputDecoration(labelText:'PASSWORD',border:OutlineInputBorder())),if(error!=null)Text(error!,style:const TextStyle(color:Colors.red)),const SizedBox(height:15),SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:()=>signIn(e.text,p.text),style:FilledButton.styleFrom(backgroundColor:paper),child:const Text('SIGN IN')))])))));}
 Widget head(String s)=>Padding(padding:const EdgeInsets.only(bottom:15),child:Text(s,style:GoogleFonts.cormorantGaramond(fontSize:29,color:paper)));
 Widget card(Widget w)=>Container(width:double.infinity,padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:Colors.white,border:Border.all(color:const Color(0xFFE8DDCB))),child:w);
 Widget body()=>RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(22),children:switch(tab){
  0=>[head('Overview'),Wrap(spacing:10,runSpacing:10,children:[stat('Projects',projects.length),stat('Skills',skills.length),stat('Journey',journey.length),stat('Unread',messages.where((m)=>m['status']=='unread').length)]),const SizedBox(height:20),head('Quick actions'),Wrap(spacing:8,children:[OutlinedButton(onPressed:()=>setState(()=>tab=1),child:const Text('Edit profile')),OutlinedButton(onPressed:()=>setState(()=>tab=2),child:const Text('Projects')),OutlinedButton(onPressed:()=>setState(()=>tab=6),child:const Text('Inbox'))])],
  1=>[head('Public profile'),Row(children:[CircleAvatar(radius:42,backgroundImage:profile?['profile_image']==null?null:NetworkImage(profile!['profile_image']),child:profile?['profile_image']==null?const Icon(Icons.person,color:gold):null),const SizedBox(width:15),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(profile?['full_name']??'Taher Islam Jahid',style:GoogleFonts.cormorantGaramond(fontSize:25)),Text(profile?['professional_title']??'',style:const TextStyle(color:muted)),Wrap(children:[TextButton(onPressed:photo,child:const Text('REPLACE PHOTO')),TextButton(onPressed:editProfile,child:const Text('EDIT DETAILS'))])]))]),card(Text(profile?['biography']??'Add a biography.',style:const TextStyle(color:muted,height:1.6)))],
  2=>records('Projects',projects,'projects',[F('title','Title'),F('slug','Slug'),F('description','Description','',3),F('technologies','Technologies (comma separated)'),F('thumbnail_url','Thumbnail URL'),F('github_url','GitHub URL'),F('live_demo_url','Live demo URL'),F('category','Category','Development'),F('display_order','Display order','0')],true),
  3=>records('Skills',skills,'skills',[F('name','Skill name'),F('category','Category','General'),F('display_order','Display order','0')]),
  4=>records('Education & experience',journey,'experiences',[F('title','Title / degree'),F('organization','Institution / organization'),F('description','Description','',3),F('start_date','Start date YYYY-MM-DD','',1,false),F('end_date','End date YYYY-MM-DD','',1,false),F('experience_type','Type','Education'),F('display_order','Display order','0')]),
  5=>records('Certificates',certs,'certifications',[F('title','Certificate title'),F('issuer','Issuer'),F('issue_date','Issue date YYYY-MM-DD','',1,false),F('credential_url','Credential URL','',1,false),F('display_order','Display order','0')]),
  _=>inbox(),
 }));
 Widget stat(String s,int n)=>SizedBox(width:150,child:card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(n.toString(),style:GoogleFonts.cormorantGaramond(fontSize:32)),Text(s.toUpperCase(),style:const TextStyle(color:muted,fontSize:9))])));
 List<Widget> records(String title,List<Map<String,dynamic>> rows,String table,List<F> fields,[bool tech=false])=>[head(title),Align(alignment:Alignment.centerLeft,child:FilledButton(onPressed:()=>saveRecord(table,null,fields,listTech:tech),style:FilledButton.styleFrom(backgroundColor:paper),child:const Text('+ ADD NEW'))),if(rows.isEmpty)card(const Text('No entries yet. Add your first item.')),for(final row in rows)Card(color:Colors.white,elevation:0,child:ListTile(title:Text((row['title']??row['name']??'').toString()),subtitle:Text((row['category']??row['organization']??row['issuer']??'').toString()+' · '+(row['published']==true?'Published':'Draft')),trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='edit')await saveRecord(table,row,fields,listTech:tech);if(v=='delete')await remove(table,row);if(v=='publish')await toggle(table,row,'published');if(v=='feature')await toggle(table,row,'featured');},itemBuilder:(_)=>[const PopupMenuItem(value:'edit',child:Text('Edit')),const PopupMenuItem(value:'publish',child:Text('Toggle publish')),if(tech)const PopupMenuItem(value:'feature',child:Text('Toggle featured')),const PopupMenuItem(value:'delete',child:Text('Delete'))])))];
 List<Widget> inbox()=>[head('Inbox & enquiries'),if(messages.isEmpty)card(const Text('No messages received yet.')),for(final m in messages)card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(m['subject']??'No subject',style:GoogleFonts.cormorantGaramond(fontSize:23)),Text((m['sender_name']??'').toString()+' · '+(m['sender_email']??'').toString()+' · '+(m['status']??'unread').toString().toUpperCase(),style:const TextStyle(color:gold,fontSize:11)),const SizedBox(height:8),Text(m['message']??'',style:const TextStyle(color:muted,height:1.5)),Wrap(children:[TextButton(onPressed:()=>messageStatus(m,'read'),child:const Text('MARK READ')),TextButton(onPressed:()=>messageStatus(m,'replied'),child:const Text('MARK REPLIED')),TextButton(onPressed:()=>messageStatus(m,'archived'),child:const Text('ARCHIVE'))])]))];
}
class F {final String key,label,initial;final int lines;final bool required;const F(this.key,this.label,[this.initial='',this.lines=1,this.required=true]);}
